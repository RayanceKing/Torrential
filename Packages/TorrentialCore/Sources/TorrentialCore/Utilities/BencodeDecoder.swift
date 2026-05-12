import Foundation

public enum BencodeError: Error {
    case invalidFormat
    case unexpectedEnd
    case unsupportedType
}

/// Simple bencode decoder for parsing .torrent files.
public struct BencodeDecoder {
    public init() {}

    public func decode(_ data: Data) throws -> BencodeValue {
        let reader = BencodeReader(data: data)
        return try reader.readValue()
    }

    public func decodeTorrentFile(_ data: Data) throws -> TorrentMetadata {
        let value = try decode(data)
        guard case .dict(let dict) = value else {
            throw BencodeError.invalidFormat
        }
        return try parseTorrentMetadata(dict)
    }

    private func parseTorrentMetadata(_ dict: [String: BencodeValue]) throws -> TorrentMetadata {
        guard let infoDict = dict["info"], case .dict(let info) = infoDict else {
            throw BencodeError.invalidFormat
        }

        let name: String
        if case .string(let n) = info["name"] {
            name = n
        } else {
            throw BencodeError.invalidFormat
        }

        let pieceLength: Int64
        if case .int(let pl) = info["piece length"] {
            pieceLength = Int64(pl)
        } else {
            throw BencodeError.invalidFormat
        }

        let pieces: Data
        if case .data(let p) = info["pieces"] {
            pieces = p
        } else {
            throw BencodeError.invalidFormat
        }

        let announce: String?
        if case .string(let a) = dict["announce"] { announce = a }
        else { announce = nil }

        let announceList: [[String]]?
        if case .array(let list) = dict["announce-list"] {
            announceList = list.compactMap { item -> [String]? in
                guard case .array(let urls) = item else { return nil }
                return urls.compactMap { if case .string(let s) = $0 { return s }; return nil }
            }
        } else { announceList = nil }

        let comment: String?
        if case .string(let c) = dict["comment"] { comment = c }
        else { comment = nil }

        let creationDate: Date?
        if case .int(let ts) = dict["creation date"] { creationDate = Date(timeIntervalSince1970: TimeInterval(ts)) }
        else { creationDate = nil }

        var files: [TorrentFileInfo] = []
        if case .array(let fileList) = info["files"] {
            for fileValue in fileList {
                guard case .dict(let fileDict) = fileValue,
                      case .array(let pathValues) = fileDict["path"],
                      case .int(let length) = fileDict["length"] else { continue }
                let path = pathValues.compactMap { if case .string(let s) = $0 { return s }; return nil }
                files.append(TorrentFileInfo(path: path, length: Int64(length)))
            }
        } else if case .int(let length) = info["length"] {
            files.append(TorrentFileInfo(path: [name], length: Int64(length)))
        }

        let infoHash = computeInfoHash(from: info)

        return TorrentMetadata(
            name: name,
            pieceLength: pieceLength,
            pieces: pieces,
            files: files,
            announce: announce,
            announceList: announceList,
            comment: comment,
            creationDate: creationDate,
            infoHash: infoHash
        )
    }

    private func computeInfoHash(from infoDict: [String: BencodeValue]) -> String {
        // Re-encode the info dict to compute SHA1
        var encoded = Data()
        encoded.append(contentsOf: "d".utf8)
        let sortedKeys = infoDict.keys.sorted()
        for key in sortedKeys {
            guard let value = infoDict[key] else { continue }
            let keyData = key.utf8
            encoded.append(contentsOf: "\(keyData.count):".utf8)
            encoded.append(contentsOf: keyData)
            encoded.append(contentsOf: encodeValue(value))
        }
        encoded.append(contentsOf: "e".utf8)

        var hasher = SHA1()
        hasher.update(data: encoded)
        let hash = hasher.finalize()
        return hash.map { String(format: "%02x", $0) }.joined()
    }

    private func encodeValue(_ value: BencodeValue) -> Data {
        switch value {
        case .string(let s):
            let utf8 = Data(s.utf8)
            return Data("\(utf8.count):".utf8) + utf8
        case .int(let i):
            return Data("i\(i)e".utf8)
        case .array(let arr):
            var data = Data("l".utf8)
            for v in arr { data.append(contentsOf: encodeValue(v)) }
            data.append(contentsOf: "e".utf8)
            return data
        case .dict(let d):
            var data = Data("d".utf8)
            for key in d.keys.sorted() {
                guard let v = d[key] else { continue }
                let kd = key.utf8
                data.append(contentsOf: "\(kd.count):".utf8)
                data.append(contentsOf: kd)
                data.append(contentsOf: encodeValue(v))
            }
            data.append(contentsOf: "e".utf8)
            return data
        case .data(let d):
            return Data("\(d.count):".utf8) + d
        }
    }
}

// MARK: - Bencode Value

public indirect enum BencodeValue: Sendable, Equatable {
    case string(String)
    case int(Int)
    case array([BencodeValue])
    case dict([String: BencodeValue])
    case data(Data)
}

// MARK: - Torrent Metadata

public struct TorrentMetadata: Sendable {
    public let name: String
    public let pieceLength: Int64
    public let pieces: Data
    public let files: [TorrentFileInfo]
    public let announce: String?
    public let announceList: [[String]]?
    public let comment: String?
    public let creationDate: Date?
    public let infoHash: String

    public var totalLength: Int64 {
        files.reduce(0) { $0 + $1.length }
    }

    public var trackers: [String] {
        var result: [String] = []
        if let a = announce { result.append(a) }
        if let list = announceList {
            for tier in list {
                result.append(contentsOf: tier)
            }
        }
        return result
    }
}

public struct TorrentFileInfo: Sendable {
    public let path: [String]
    public let length: Int64

    public var pathString: String { path.joined(separator: "/") }
}

// MARK: - Bencode Reader

private final class BencodeReader {
    let data: Data
    var index: Data.Index

    init(data: Data) {
        self.data = data
        self.index = data.startIndex
    }

    func peek() -> UInt8? {
        guard index < data.endIndex else { return nil }
        return data[index]
    }

    func readByte() throws -> UInt8 {
        guard index < data.endIndex else { throw BencodeError.unexpectedEnd }
        defer { index = data.index(after: index) }
        return data[index]
    }

    func readValue() throws -> BencodeValue {
        guard let byte = peek() else { throw BencodeError.unexpectedEnd }

        switch byte {
        case UInt8(ascii: "i"):
            return try readInt()
        case UInt8(ascii: "l"):
            return try readList()
        case UInt8(ascii: "d"):
            return try readDict()
        case UInt8(ascii: "0")...UInt8(ascii: "9"):
            return try readStringOrData()
        default:
            throw BencodeError.invalidFormat
        }
    }

    func readInt() throws -> BencodeValue {
        _ = try readByte() // 'i'
        var numStr = ""
        while let b = peek(), b != UInt8(ascii: "e") {
            numStr.append(Character(UnicodeScalar(try readByte())))
        }
        guard peek() == UInt8(ascii: "e") else { throw BencodeError.invalidFormat }
        _ = try readByte() // 'e'
        guard let n = Int(numStr) else { throw BencodeError.invalidFormat }
        return .int(n)
    }

    func readStringOrData() throws -> BencodeValue {
        var lenStr = ""
        while let b = peek(), b != UInt8(ascii: ":") {
            lenStr.append(Character(UnicodeScalar(try readByte())))
        }
        _ = try readByte() // ':'
        guard let len = Int(lenStr) else { throw BencodeError.invalidFormat }
        let start = index
        let end = data.index(start, offsetBy: len, limitedBy: data.endIndex) ?? data.endIndex
        guard data.distance(from: start, to: end) == len else { throw BencodeError.unexpectedEnd }
        index = end
        let slice = data[start..<end]
        if let str = String(data: slice, encoding: .utf8) {
            return .string(str)
        }
        return .data(slice)
    }

    func readList() throws -> BencodeValue {
        _ = try readByte() // 'l'
        var items: [BencodeValue] = []
        while let b = peek(), b != UInt8(ascii: "e") {
            items.append(try readValue())
        }
        guard peek() == UInt8(ascii: "e") else { throw BencodeError.invalidFormat }
        _ = try readByte() // 'e'
        return .array(items)
    }

    func readDict() throws -> BencodeValue {
        _ = try readByte() // 'd'
        var dict: [String: BencodeValue] = [:]
        while let b = peek(), b != UInt8(ascii: "e") {
            let keyValue = try readStringOrData()
            guard case .string(let key) = keyValue else { throw BencodeError.invalidFormat }
            dict[key] = try readValue()
        }
        guard peek() == UInt8(ascii: "e") else { throw BencodeError.invalidFormat }
        _ = try readByte() // 'e'
        return .dict(dict)
    }
}

// MARK: - SHA1 (minimal implementation)

private struct SHA1 {
    private var h0: UInt32 = 0x67452301
    private var h1: UInt32 = 0xEFCDAB89
    private var h2: UInt32 = 0x98BADCFE
    private var h3: UInt32 = 0x10325476
    private var h4: UInt32 = 0xC3D2E1F0
    private var ml: UInt64 = 0
    private var buffer: [UInt8] = []

    mutating func update(data: Data) {
        for byte in data {
            buffer.append(byte)
            ml += 1
            if buffer.count == 64 { processBlock() }
        }
    }

    mutating func finalize() -> [UInt8] {
        let totalBits = ml * 8
        buffer.append(0x80)
        while buffer.count % 64 != 56 { buffer.append(0) }
        buffer.append(contentsOf: withUnsafeBytes(of: totalBits.bigEndian) { Array($0) })
        while buffer.count >= 64 { processBlock() }
        var result: [UInt8] = []
        for h in [h0, h1, h2, h3, h4] {
            result.append(contentsOf: withUnsafeBytes(of: h.bigEndian) { Array($0) })
        }
        return result
    }

    private mutating func processBlock() {
        var w = [UInt32](repeating: 0, count: 80)
        for i in 0..<16 {
            w[i] = UInt32(buffer[i * 4]) << 24
                 | UInt32(buffer[i * 4 + 1]) << 16
                 | UInt32(buffer[i * 4 + 2]) << 8
                 | UInt32(buffer[i * 4 + 3])
        }
        for i in 16..<80 {
            w[i] = leftRotate(w[i-3] ^ w[i-8] ^ w[i-14] ^ w[i-16], 1)
        }
        var a = h0, b = h1, c = h2, d = h3, e = h4
        for i in 0..<80 {
            let (f, k): (UInt32, UInt32)
            if i < 20 { f = (b & c) | (~b & d); k = 0x5A827999 }
            else if i < 40 { f = b ^ c ^ d; k = 0x6ED9EBA1 }
            else if i < 60 { f = (b & c) | (b & d) | (c & d); k = 0x8F1BBCDC }
            else { f = b ^ c ^ d; k = 0xCA62C1D6 }
            let temp = leftRotate(a, 5) &+ f &+ e &+ k &+ w[i]
            e = d; d = c; c = leftRotate(b, 30); b = a; a = temp
        }
        h0 = h0 &+ a; h1 = h1 &+ b; h2 = h2 &+ c; h3 = h3 &+ d; h4 = h4 &+ e
        buffer.removeFirst(64)
    }

    private func leftRotate(_ x: UInt32, _ n: UInt32) -> UInt32 {
        (x << n) | (x >> (32 - n))
    }
}
