import Foundation
import OSLog

#if canImport(Darwin)
import Darwin
#endif

public actor EngineManager {
    private let logger = Logger(subsystem: "com.stuwang.Torrential", category: "EngineManager")
    private var process: EngineProcess?
    private var state: EngineState = .stopped
    private var currentPort: Int = 0
    private var currentSecret: String = ""
    private var currentPID: Int32?
    private var startedAt: Date?
    private var client: Aria2Client?
    private var monitorTask: Task<Void, Never>?
    private var generation: Int = 0
    private var shutdownContinuation: CheckedContinuation<Void, Never>?

    public init() {}

    // MARK: - Port Management

    public nonisolated static func findFreePort() -> Int {
        let range = 6800..<6900
        for port in range {
            if portIsAvailable(port) {
                return port
            }
        }
        // Expanded range if default range is full
        for port in 7000..<7100 {
            if portIsAvailable(port) {
                return port
            }
        }
        return 6800
    }

    private nonisolated static func portIsAvailable(_ port: Int) -> Bool {
        let sock = socket(AF_INET, SOCK_STREAM, 0)
        guard sock >= 0 else { return false }
        defer { close(sock) }

        var addr = sockaddr_in()
        addr.sin_family = sa_family_t(AF_INET)
        addr.sin_port = UInt16(port).bigEndian
        addr.sin_addr.s_addr = INADDR_LOOPBACK.bigEndian

        let result = withUnsafePointer(to: &addr) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                bind(sock, $0, socklen_t(MemoryLayout<sockaddr_in>.size))
            }
        }
        return result == 0
    }

    // MARK: - Queries

    public var isRunning: Bool {
        state == .running
    }

    public var currentState: EngineState {
        state
    }

    public func getClient() -> Aria2Client? {
        guard state == .running else { return nil }
        return client
    }

    public func getInfo() -> EngineInfo {
        EngineInfo(state: state, port: currentPort, pid: currentPID, version: nil, startedAt: startedAt)
    }

    // MARK: - Start

    public func start(config: EngineConfiguration? = nil) async throws {
        guard state == .stopped || state == .crashed else {
            logger.warning("Engine already \(self.state.rawValue), ignoring start")
            return
        }

        state = .starting
        generation += 1
        let gen = generation
        notifyStateChange()

        let port = Self.findFreePort()
        let secret = config?.rpcSecret ?? UUID().uuidString.replacingOccurrences(of: "-", with: "")
        currentPort = port
        currentSecret = secret

        let binaryURL = resolveBinaryPath()
        logger.info("Starting aria2c at \(binaryURL.path) on port \(port)")

        let sessionDir = try resolveSessionDir()
        let sessionFile = sessionDir.appendingPathComponent("aria2.session")

        let cfg = config ?? EngineConfiguration()
        let args = EngineArgs.build(
            port: port,
            secret: secret,
            downloadDir: cfg.downloadDir,
            maxConcurrent: cfg.maxConcurrentDownloads,
            maxDownloadLimit: cfg.maxOverallDownloadLimit,
            maxUploadLimit: cfg.maxOverallUploadLimit,
            dhtEnabled: cfg.dhtEnabled,
            pexEnabled: cfg.pexEnabled,
            lpdEnabled: cfg.lpdEnabled,
            encryptionEnabled: cfg.encryptionEnabled,
            listenPort: cfg.btListenPort,
            maxPeers: cfg.btMaxPeers,
            seedRatio: cfg.seedRatioLimit,
            seedTime: cfg.seedTimeLimit,
            split: cfg.split,
            maxConnPerServer: cfg.maxConnectionPerServer,
            sessionFile: sessionFile,
            inputFile: sessionFile
        )

        let proc = EngineProcess()
        proc.setExecutable(binaryURL)
        proc.setArguments(args)
        proc.terminationHandler = { [weak self] _ in
            Task { await self?.handleProcessExit(generation: gen) }
        }

        try proc.launch()
        startedAt = Date()
        process = proc

        // Wait for HTTP endpoint to respond
        let tmpClient = Aria2Client(host: "127.0.0.1", port: port, secret: secret, timeout: 3)
        let ready = await waitForReady(client: tmpClient, maxRetries: 20, delay: 0.25)

        guard ready else {
            proc.terminate()
            state = .crashed
            notifyStateChange()
            throw EngineError.failedToStart("Aria2 did not respond within 5 seconds")
        }

        currentPID = proc.pid
        client = tmpClient
        state = .running
        notifyStateChange()
        logger.info("Engine started — aria2c PID \(proc.pid) on port \(port)")

        startMonitor(proc: proc)
    }

    private func waitForReady(client: Aria2Client, maxRetries: Int, delay: TimeInterval) async -> Bool {
        for _ in 0..<maxRetries {
            if await client.ping() {
                return true
            }
            try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
        }
        return false
    }

    // MARK: - Stop

    public func stop() async {
        guard state == .running || state == .starting else { return }

        state = .stopping
        notifyStateChange()
        logger.info("Stopping engine...")

        if let c = client {
            _ = try? await c.saveSession()
            _ = try? await c.shutdown(force: false)
        }

        // Wait up to 5 seconds for graceful exit
        await withCheckedContinuation { continuation in
            self.shutdownContinuation = continuation
            Task {
                try? await Task.sleep(nanoseconds: 5_000_000_000)
                continuation.resume()
            }
        }
        shutdownContinuation = nil

        if process?.isRunning == true {
            logger.warning("Forcing aria2c termination")
            process?.terminate()
        }

        monitorTask?.cancel()
        monitorTask = nil
        client = nil
        state = .stopped
        currentPID = nil
        process = nil
        notifyStateChange()
        logger.info("Engine stopped")
    }

    // MARK: - Restart

    public func restart(config: EngineConfiguration? = nil) async throws {
        await stop()
        try await Task.sleep(nanoseconds: 500_000_000)
        try await start(config: config)
    }

    // MARK: - Process Exit Handling

    private func handleProcessExit(generation gen: Int) {
        guard gen == generation else { return }

        if state == .running {
            logger.error("Aria2c exited unexpectedly")
            state = .crashed
            client = nil
            currentPID = nil
            process = nil
            notifyStateChange()
        } else if state == .stopping {
            shutdownContinuation?.resume()
            shutdownContinuation = nil
        }
    }

    // MARK: - Monitor

    private func startMonitor(proc: EngineProcess) {
        monitorTask?.cancel()
        let stdoutLogger = Logger(subsystem: "com.stuwang.Torrential", category: "aria2c-out")
        let stderrLogger = Logger(subsystem: "com.stuwang.Torrential", category: "aria2c-err")

        monitorTask = Task {
            let stdoutHandle = proc.stdoutPipe.fileHandleForReading
            stdoutHandle.readabilityHandler = { handle in
                let data = handle.availableData
                guard !data.isEmpty else { return }
                if let str = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines), !str.isEmpty {
                    stdoutLogger.debug("\(str)")
                }
            }

            let stderrHandle = proc.stderrPipe.fileHandleForReading
            stderrHandle.readabilityHandler = { handle in
                let data = handle.availableData
                guard !data.isEmpty else { return }
                if let str = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines), !str.isEmpty {
                    stderrLogger.warning("\(str)")
                }
            }
        }
    }

    // MARK: - Binary Path Resolution

    private func resolveBinaryPath() -> URL {
        if let customPath = UserDefaults.standard.string(forKey: "aria2BinaryPath"),
           FileManager.default.fileExists(atPath: customPath) {
            return URL(fileURLWithPath: customPath)
        }

        // Bundle resources
        if let resourcesURL = Bundle.main.resourceURL {
            #if arch(arm64)
            let armURL = resourcesURL.appendingPathComponent("binaries/aria2c-arm64")
            if FileManager.default.fileExists(atPath: armURL.path) {
                return armURL
            }
            #elseif arch(x86_64)
            let intelURL = resourcesURL.appendingPathComponent("binaries/aria2c-x86_64")
            if FileManager.default.fileExists(atPath: intelURL.path) {
                return intelURL
            }
            #endif

            let genericURL = resourcesURL.appendingPathComponent("binaries/aria2c")
            if FileManager.default.fileExists(atPath: genericURL.path) {
                return genericURL
            }
        }

        // Fall back to PATH lookup
        return URL(fileURLWithPath: "/usr/local/bin/aria2c")
    }

    // MARK: - Session Directory

    private func resolveSessionDir() throws -> URL {
        let appSupport = try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let dir = appSupport.appendingPathComponent("Torrential")
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    // MARK: - Notifications

    private func notifyStateChange() {
        let info = getInfo()
        Task { @MainActor in
            NotificationCenter.default.post(
                name: .engineStateDidChange,
                object: nil,
                userInfo: ["info": info]
            )
            switch info.state {
            case .crashed:
                NotificationCenter.default.post(name: .engineCrashed, object: nil)
            case .running:
                NotificationCenter.default.post(name: .engineStarted, object: nil)
            case .stopped:
                NotificationCenter.default.post(name: .engineStopped, object: nil)
            default: break
            }
        }
    }
}

// MARK: - Engine Error

public enum EngineError: Error, Sendable {
    case failedToStart(String)
    case binaryNotFound
    case portUnavailable
}

extension EngineError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .failedToStart(let reason): return "Failed to start engine: \(reason)"
        case .binaryNotFound: return "aria2c binary not found"
        case .portUnavailable: return "No available port for aria2c"
        }
    }
}
