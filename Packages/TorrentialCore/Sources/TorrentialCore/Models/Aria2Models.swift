import Foundation

// MARK: - JSON Value for heterogeneous RPC params

public enum JSONValue: Codable, Sendable {
    case string(String)
    case int(Int)
    case double(Double)
    case bool(Bool)
    case array([JSONValue])
    case dict([String: JSONValue])
    case null

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if container.decodeNil() { self = .null }
        else if let v = try? container.decode(String.self) { self = .string(v) }
        else if let v = try? container.decode(Int.self) { self = .int(v) }
        else if let v = try? container.decode(Double.self) { self = .double(v) }
        else if let v = try? container.decode(Bool.self) { self = .bool(v) }
        else if let v = try? container.decode([JSONValue].self) { self = .array(v) }
        else if let v = try? container.decode([String: JSONValue].self) { self = .dict(v) }
        else { throw DecodingError.typeMismatch(JSONValue.self, DecodingError.Context(codingPath: decoder.codingPath, debugDescription: "Unexpected JSON value")) }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .string(let v): try container.encode(v)
        case .int(let v): try container.encode(v)
        case .double(let v): try container.encode(v)
        case .bool(let v): try container.encode(v)
        case .array(let v): try container.encode(v)
        case .dict(let v): try container.encode(v)
        case .null: try container.encodeNil()
        }
    }
}

// MARK: - Download Status

public enum DownloadStatus: String, Codable, CaseIterable, Sendable {
    case active
    case waiting
    case paused
    case error
    case complete
    case removed
    case unknown
}

// MARK: - Global Stat

public struct Aria2GlobalStat: Codable, Sendable {
    public let downloadSpeed: String
    public let uploadSpeed: String
    public let numActive: String
    public let numWaiting: String
    public let numStopped: String
    public let numStoppedTotal: String

    public var downloadSpeedInt: Int64 { Int64(downloadSpeed) ?? 0 }
    public var uploadSpeedInt: Int64 { Int64(uploadSpeed) ?? 0 }
    public var activeCount: Int { Int(numActive) ?? 0 }
    public var waitingCount: Int { Int(numWaiting) ?? 0 }
    public var stoppedCount: Int { Int(numStopped) ?? 0 }
}

// MARK: - Version Info

public struct Aria2VersionInfo: Codable, Sendable {
    public let version: String
    public let enabledFeatures: [String]
}

// MARK: - URI Info

public struct Aria2URIInfo: Codable, Sendable {
    public let uri: String
    public let status: String
}

// MARK: - File Info

public struct Aria2FileInfo: Codable, Sendable {
    public let index: String
    public let path: String
    public let length: String
    public let completedLength: String
    public let selected: String
    public let uris: [Aria2URIInfo]?

    public var indexInt: Int { Int(index) ?? 0 }
    public var lengthInt: Int64 { Int64(length) ?? 0 }
    public var completedLengthInt: Int64 { Int64(completedLength) ?? 0 }
    public var isSelected: Bool { selected != "false" }
}

// MARK: - BitTorrent Info

public struct Aria2BitTorrentInfo: Codable, Sendable {
    public let announceList: [[String]]?
    public let comment: String?
    public let creationDate: Int?
    public let mode: String?
    public let info: Aria2BTInfo?
    public let metadata: Bool?
}

public struct Aria2BTInfo: Codable, Sendable {
    public let name: String?
    public let pieceLength: Int64?
    public let pieces: String?
    public let files: [Aria2BTFileInfo]?
    public let privateField: Int?

    enum CodingKeys: String, CodingKey {
        case name, pieceLength, pieces, files
        case privateField = "private"
    }
}

public struct Aria2BTFileInfo: Codable, Sendable {
    public let path: [String]
    public let length: Int64

    public var pathString: String { path.joined(separator: "/") }
}

// MARK: - Peer Info

public struct Aria2PeerInfo: Codable, Sendable {
    public let peerId: String?
    public let ip: String
    public let port: Int
    public let bitfield: String?
    public let amChoking: String?
    public let peerChoking: String?
    public let downloadSpeed: String?
    public let uploadSpeed: String?
    public let seeder: String?
    public let client: String?

    public var downloadSpeedInt: Int64 { Int64(downloadSpeed ?? "0") ?? 0 }
    public var uploadSpeedInt: Int64 { Int64(uploadSpeed ?? "0") ?? 0 }
    public var isSeeder: Bool { seeder == "true" }
    public var isAmChoking: Bool { amChoking == "true" }
    public var isPeerChoking: Bool { peerChoking == "true" }
}

// MARK: - Server Info (Tracker)

public struct Aria2ServerInfo: Codable, Sendable {
    public let index: String
    public let servers: [Aria2ServerDetail]?
}

public struct Aria2ServerDetail: Codable, Sendable {
    public let uri: String
    public let currentUri: String?
    public let downloadSpeed: String?
}

// MARK: - Task Status (Main)

public struct Aria2TaskStatus: Codable, Sendable {
    public let gid: String
    public let status: String?
    public let totalLength: String?
    public let completedLength: String?
    public let downloadSpeed: String?
    public let uploadSpeed: String?
    public let uploadLength: String?
    public let connections: String?
    public let errorCode: String?
    public let errorMessage: String?
    public let numSeeders: String?
    public let seeder: String?
    public let pieceLength: String?
    public let numPieces: String?
    public let followedBy: [String]?
    public let following: String?
    public let belongsTo: String?
    public let dir: String?
    public let files: [Aria2FileInfo]?
    public let bittorrent: Aria2BitTorrentInfo?
    public let infoHash: String?

    public var statusEnum: DownloadStatus {
        guard let s = status else { return .unknown }
        return DownloadStatus(rawValue: s) ?? .unknown
    }

    public var totalLengthInt: Int64 { Int64(totalLength ?? "0") ?? 0 }
    public var completedLengthInt: Int64 { Int64(completedLength ?? "0") ?? 0 }
    public var downloadSpeedInt: Int64 { Int64(downloadSpeed ?? "0") ?? 0 }
    public var uploadSpeedInt: Int64 { Int64(uploadSpeed ?? "0") ?? 0 }
    public var connectionsInt: Int { Int(connections ?? "0") ?? 0 }
    public var numSeedersInt: Int { Int(numSeeders ?? "0") ?? 0 }
    public var isSeeder: Bool { seeder == "true" }
    public var progress: Double {
        let t = totalLengthInt
        guard t > 0 else { return 0 }
        return Double(completedLengthInt) / Double(t)
    }
}
