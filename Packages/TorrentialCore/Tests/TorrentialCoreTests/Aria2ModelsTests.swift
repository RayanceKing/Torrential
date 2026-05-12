import Testing
import Foundation
@testable import TorrentialCore

struct Aria2ModelsTests {

    @Test func decodeGlobalStat() throws {
        let json = """
        {
            "jsonrpc": "2.0",
            "id": "1",
            "result": {
                "downloadSpeed": "1048576",
                "uploadSpeed": "524288",
                "numActive": "3",
                "numWaiting": "2",
                "numStopped": "1",
                "numStoppedTotal": "5"
            }
        }
        """.data(using: .utf8)!

        let response = try JSONDecoder().decode(Aria2Response<Aria2GlobalStat>.self, from: json)
        #expect(response.result?.downloadSpeedInt == 1048576)
        #expect(response.result?.activeCount == 3)
    }

    @Test func decodeTaskStatus() throws {
        let json = """
        {
            "jsonrpc": "2.0",
            "id": "1",
            "result": {
                "gid": "abc123",
                "status": "active",
                "totalLength": "104857600",
                "completedLength": "52428800",
                "downloadSpeed": "2097152",
                "uploadSpeed": "131072",
                "connections": "12",
                "numSeeders": "5",
                "seeder": "false",
                "files": [],
                "dir": "/Downloads"
            }
        }
        """.data(using: .utf8)!

        let response = try JSONDecoder().decode(Aria2Response<Aria2TaskStatus>.self, from: json)
        let task = response.result
        #expect(task != nil)
        #expect(task?.gid == "abc123")
        #expect(task?.statusEnum == .active)
        #expect(task?.progress == 0.5)
        #expect(task?.totalLengthInt == 104857600)
    }

    @Test func decodeVersion() throws {
        let json = """
        {
            "jsonrpc": "2.0",
            "id": "1",
            "result": {
                "version": "1.36.0",
                "enabledFeatures": ["Async DNS", "BitTorrent", "Firefox3 Cookie"]
            }
        }
        """.data(using: .utf8)!

        let response = try JSONDecoder().decode(Aria2Response<Aria2VersionInfo>.self, from: json)
        #expect(response.result?.version == "1.36.0")
        #expect(response.result?.enabledFeatures.contains("BitTorrent") == true)
    }

    @Test func decodeRPCError() throws {
        let json = """
        {
            "jsonrpc": "2.0",
            "id": "1",
            "error": {
                "code": 1,
                "message": "GID not found"
            }
        }
        """.data(using: .utf8)!

        let response = try JSONDecoder().decode(Aria2Response<Aria2GlobalStat>.self, from: json)
        #expect(response.error?.code == 1)
        #expect(response.result == nil)
    }
}
