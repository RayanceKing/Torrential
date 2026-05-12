import Foundation
import SwiftData
import SwiftUI
import OSLog

@MainActor
@Observable
public final class AppCoordinator {
    private let logger = Logger(subsystem: "com.stuwang.Torrential", category: "AppCoordinator")

    public let engineManager: EngineManager
    public let statService: StatService
    public let taskMonitor: TaskMonitor
    public let speedScheduler: SpeedScheduler
    public let notificationService: NotificationService
    public let upnpService: UPnPService
    public let modelContainer: ModelContainer

    public var engineState: EngineState = .stopped
    public var globalStat: Aria2GlobalStat = .zero
    public var settings: AppSettings = AppSettings()
    public var engineError: String?
    public var isRestarting: Bool = false
    public private(set) var enginePort: Int = 0
    public private(set) var enginePID: Int32?

    public init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
        self.engineManager = EngineManager()
        self.statService = StatService()
        self.taskMonitor = TaskMonitor()
        self.speedScheduler = SpeedScheduler()
        self.notificationService = NotificationService()
        self.upnpService = UPnPService()

        let context = modelContainer.mainContext
        self.settings = AppSettings.singleton(context)

        setupObservers()
    }

    private func setupObservers() {
        NotificationCenter.default.addObserver(
            forName: .engineStateDidChange,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            let info = notification.userInfo?["info"] as? EngineInfo
            MainActor.assumeIsolated {
                guard let self, let info else { return }
                self.handleEngineStateChange(info)
            }
        }

        NotificationCenter.default.addObserver(
            forName: .statDidUpdate,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            let stat = notification.userInfo?["stat"] as? Aria2GlobalStat
            MainActor.assumeIsolated {
                guard let self, let stat else { return }
                self.globalStat = stat
            }
        }
    }

    private func handleEngineStateChange(_ info: EngineInfo) {
        engineState = info.state
        enginePort = info.port
        enginePID = info.pid
        switch info.state {
        case .crashed:
            engineError = "The download engine crashed unexpectedly."
            logger.error("Engine crashed — auto-restarting")
            Task {
                await notificationService.notifyEngineCrashed()
                try? await Task.sleep(nanoseconds: 3_000_000_000)
                await autoRestart()
            }
        case .running:
            engineError = nil
            onEngineStarted()
        case .stopped:
            engineError = nil
        case .starting, .stopping:
            break
        }
    }

    private func onEngineStarted() {
        isRestarting = false
        let config = makeConfig()
        Task {
            guard let client = await engineManager.getClient() else { return }
            await statService.start(client: client)
            await taskMonitor.start(client: client, modelContainer: modelContainer)
            await speedScheduler.start(client: client)
            await speedScheduler.applySchedule(config)
            _ = await notificationService.requestPermission()
        }
    }

    // MARK: - Config Helper

    private func makeConfig() -> EngineConfiguration {
        EngineConfiguration(from: settings)
    }

    // MARK: - Start / Stop

    public func startEngine() async throws {
        engineError = nil
        try await engineManager.start(config: makeConfig())
    }

    public func stopEngine() async {
        await speedScheduler.stop()
        await taskMonitor.stop()
        await statService.stop()
        await engineManager.stop()
    }

    private func autoRestart() async {
        isRestarting = true
        do {
            try await engineManager.restart(config: makeConfig())
        } catch {
            logger.error("Auto-restart failed: \(error.localizedDescription)")
            engineError = "Engine restart failed: \(error.localizedDescription)"
            isRestarting = false
        }
    }

    public func restartEngine() async throws {
        await speedScheduler.stop()
        await taskMonitor.stop()
        await statService.stop()
        isRestarting = true
        try await engineManager.restart(config: makeConfig())
    }

    // MARK: - Client Helper

    private func requireClient() async throws -> Aria2Client {
        guard let client = await engineManager.getClient() else {
            throw Aria2ClientError.notRunning
        }
        return client
    }

    // MARK: - Download Operations

    public func addDownload(uri: String) async throws -> String {
        let client = try await requireClient()
        return try await client.addUri([uri], options: ["dir": settings.downloadDir])
    }

    public func addTorrentFile(data: Data, name: String? = nil) async throws -> String {
        let client = try await requireClient()
        var options: [String: String] = ["dir": settings.downloadDir]
        if let name { options["out"] = name }
        return try await client.addTorrent(data, options: options)
    }

    public func addMagnet(magnetURI: String) async throws -> String {
        try await addDownload(uri: magnetURI)
    }

    public func pauseTask(_ gid: String) async throws {
        _ = try await requireClient().pause(gid)
    }

    public func resumeTask(_ gid: String) async throws {
        _ = try await requireClient().unpause(gid)
    }

    public func removeTask(_ gid: String, deleteData: Bool = false) async throws {
        let client = try await requireClient()
        if deleteData {
            _ = try await client.forceRemove(gid)
        } else {
            _ = try await client.remove(gid)
        }
    }

    public func pauseAll() async throws {
        _ = try await requireClient().pauseAll()
    }

    public func resumeAll() async throws {
        _ = try await requireClient().unpauseAll()
    }

    // MARK: - Speed Control

    public func setSpeedLimit(download: Int64?, upload: Int64?) async throws {
        let client = try await requireClient()
        var options: [String: String] = [:]
        if let dl = download { options["max-overall-download-limit"] = "\(dl)" }
        if let ul = upload { options["max-overall-upload-limit"] = "\(ul)" }
        if !options.isEmpty { _ = try await client.changeGlobalOption(options) }
        if let dl = download { settings.maxOverallDownloadLimit = dl }
        if let ul = upload { settings.maxOverallUploadLimit = ul }
    }

    // MARK: - Settings

    public func updateSettings(_ newSettings: AppSettings) async {
        settings = newSettings
        guard let client = await engineManager.getClient() else { return }
        var globalOptions: [String: String] = [:]
        globalOptions["max-concurrent-downloads"] = "\(newSettings.maxConcurrentDownloads)"
        globalOptions["max-connection-per-server"] = "\(newSettings.maxConnectionPerServer)"
        if newSettings.maxOverallDownloadLimit > 0 {
            globalOptions["max-overall-download-limit"] = "\(newSettings.maxOverallDownloadLimit)"
        } else {
            globalOptions["max-overall-download-limit"] = "0"
        }
        if newSettings.maxOverallUploadLimit > 0 {
            globalOptions["max-overall-upload-limit"] = "\(newSettings.maxOverallUploadLimit)"
        } else {
            globalOptions["max-overall-upload-limit"] = "0"
        }
        _ = try? await client.changeGlobalOption(globalOptions)
    }

    // MARK: - Shutdown

    public func shutdown() async {
        logger.info("Shutting down...")
        await speedScheduler.stop()
        await taskMonitor.stop()
        await statService.stop()
        await engineManager.stop()
        logger.info("Shutdown complete")
    }

    // MARK: - Model Container Factory

    public static func createModelContainer() -> ModelContainer {
        let schema = Schema([
            DownloadTask.self,
            TaskFile.self,
            Tracker.self,
            AppSettings.self,
            DownloadHistory.self,
        ])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false, allowsSave: true)
        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }
}
