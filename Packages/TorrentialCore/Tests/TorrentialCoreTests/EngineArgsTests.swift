import Testing
import Foundation
@testable import TorrentialCore

struct EngineArgsTests {

    @Test func buildBasicArgs() {
        let args = EngineArgs.build(
            port: 6800,
            secret: "test-secret"
        )
        #expect(args.contains("--enable-rpc"))
        #expect(args.contains("--rpc-listen-port=6800"))
        #expect(args.contains("--rpc-secret=test-secret"))
        #expect(args.contains("--rpc-allow-origin-all"))
        #expect(args.contains("--no-conf"))
    }

    @Test func buildArgsWithDownloadDir() {
        let args = EngineArgs.build(
            port: 6800,
            secret: "test",
            downloadDir: "/Downloads"
        )
        #expect(args.contains("--dir=/Downloads"))
    }

    @Test func buildArgsWithSpeedLimits() {
        let args = EngineArgs.build(
            port: 6800,
            secret: "test",
            maxDownloadLimit: 1024 * 1024,
            maxUploadLimit: 512 * 1024
        )
        #expect(args.contains("--max-overall-download-limit=1048576"))
        #expect(args.contains("--max-overall-upload-limit=524288"))
    }

    @Test func buildArgsWithDHTDisabled() {
        let args = EngineArgs.build(
            port: 6800,
            secret: "test",
            dhtEnabled: false
        )
        #expect(args.contains("--enable-dht=false"))
    }

    @Test func buildArgsWithSessionFile() {
        let sessionFile = URL(fileURLWithPath: "/tmp/session")
        let args = EngineArgs.build(
            port: 6800,
            secret: "test",
            sessionFile: sessionFile
        )
        #expect(args.contains("--save-session=/tmp/session"))
    }
}
