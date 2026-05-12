import Foundation

public struct EngineArgs: Sendable {

    public static func build(
        port: Int,
        secret: String,
        downloadDir: String? = nil,
        maxConcurrent: Int = 5,
        maxDownloadLimit: Int64 = 0,
        maxUploadLimit: Int64 = 0,
        dhtEnabled: Bool = true,
        pexEnabled: Bool = true,
        lpdEnabled: Bool = true,
        encryptionEnabled: Bool = false,
        listenPort: Int = 6881,
        maxPeers: Int = 55,
        seedRatio: Double = 1.0,
        seedTime: Int = 60,
        split: Int = 5,
        maxConnPerServer: Int = 16,
        sessionFile: URL? = nil,
        inputFile: URL? = nil,
        logLevel: String = "notice"
    ) -> [String] {
        var args: [String] = []

        args.append("--enable-rpc")
        args.append("--rpc-listen-port=\(port)")
        args.append("--rpc-secret=\(secret)")
        args.append("--rpc-allow-origin-all")

        if let dir = downloadDir {
            args.append("--dir=\(dir)")
        }

        args.append("--max-concurrent-downloads=\(maxConcurrent)")
        args.append("--max-connection-per-server=\(maxConnPerServer)")
        args.append("--split=\(split)")

        if maxDownloadLimit > 0 {
            args.append("--max-overall-download-limit=\(maxDownloadLimit)")
        }
        if maxUploadLimit > 0 {
            args.append("--max-overall-upload-limit=\(maxUploadLimit)")
        }

        // BitTorrent
        if !dhtEnabled { args.append("--enable-dht=false") }
        if !pexEnabled { args.append("--enable-peer-exchange=false") }
        if !lpdEnabled { args.append("--bt-enable-lpd=false") }
        if encryptionEnabled { args.append("--bt-require-crypto=true") }
        args.append("--listen-port=\(listenPort)")
        args.append("--bt-max-peers=\(maxPeers)")

        // Seeding behavior
        args.append("--seed-ratio=\(seedRatio)")
        args.append("--seed-time=\(seedTime)")

        // Session persistence
        if let session = sessionFile {
            args.append("--save-session=\(session.path)")
        }
        if let input = inputFile {
            args.append("--input-file=\(input.path)")
        }

        // Logging
        args.append("--log-level=\(logLevel)")
        args.append("--console-log-level=\(logLevel)")

        // Disable config file to keep behavior predictable
        args.append("--no-conf")

        // Disk cache
        args.append("--disk-cache=16M")
        args.append("--file-allocation=none")

        // Other defaults
        args.append("--check-integrity=true")
        args.append("--continue=true")

        return args
    }
}
