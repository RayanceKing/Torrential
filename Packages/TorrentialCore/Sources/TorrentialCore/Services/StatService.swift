import Foundation
import OSLog

public actor StatService {
    private let logger = Logger(subsystem: "com.stuwang.Torrential", category: "StatService")
    private var pollTask: Task<Void, Never>?
    private weak var client: Aria2Client?

    public private(set) var globalStat: Aria2GlobalStat = .zero
    public private(set) var isPolling: Bool = false

    public init() {}

    public func start(client: Aria2Client, interval: TimeInterval = 2.0) {
        self.client = client
        isPolling = true
        pollTask?.cancel()
        pollTask = Task { [weak self] in
            guard let self else { return }
            while !Task.isCancelled {
                await self.poll()
                try? await Task.sleep(nanoseconds: UInt64(interval * 1_000_000_000))
            }
        }
    }

    public func stop() {
        isPolling = false
        pollTask?.cancel()
        pollTask = nil
        client = nil
    }

    private func poll() async {
        guard let client = client else { return }
        do {
            let stat = try await client.getGlobalStat()
            globalStat = stat
            let statCopy = stat
            Task { @MainActor in
                NotificationCenter.default.post(
                    name: .statDidUpdate,
                    object: nil,
                    userInfo: ["stat": statCopy]
                )
            }
        } catch {
            logger.warning("Stat poll failed: \(error.localizedDescription)")
        }
    }
}

extension Aria2GlobalStat {
    public static let zero = Aria2GlobalStat(
        downloadSpeed: "0",
        uploadSpeed: "0",
        numActive: "0",
        numWaiting: "0",
        numStopped: "0",
        numStoppedTotal: "0"
    )
}

extension Notification.Name {
    public static let statDidUpdate = Notification.Name("statDidUpdate")
    public static let tasksDidChange = Notification.Name("tasksDidChange")
}
