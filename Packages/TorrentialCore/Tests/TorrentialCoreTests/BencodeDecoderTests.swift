import Testing
import Foundation
@testable import TorrentialCore

struct BencodeDecoderTests {

    @Test func decodeString() throws {
        let data = Data("4:spam".utf8)
        let decoder = BencodeDecoder()
        let result = try decoder.decode(data)
        #expect(result == .string("spam"))
    }

    @Test func decodeInt() throws {
        let data = Data("i42e".utf8)
        let decoder = BencodeDecoder()
        let result = try decoder.decode(data)
        #expect(result == .int(42))
    }

    @Test func decodeList() throws {
        let data = Data("l4:spam4:eggse".utf8)
        let decoder = BencodeDecoder()
        let result = try decoder.decode(data)
        guard case .array(let arr) = result else {
            Issue.record("Expected array")
            return
        }
        #expect(arr.count == 2)
        #expect(arr[0] == .string("spam"))
        #expect(arr[1] == .string("eggs"))
    }

    @Test func decodeDict() throws {
        let data = Data("d3:cow3:moo4:spam4:eggse".utf8)
        let decoder = BencodeDecoder()
        let result = try decoder.decode(data)
        guard case .dict(let dict) = result else {
            Issue.record("Expected dict")
            return
        }
        #expect(dict["cow"] == .string("moo"))
        #expect(dict["spam"] == .string("eggs"))
    }
}
