import Foundation
import SwiftData
import OSLog

public actor TaskMonitor {
    private let logger = Logger(subsystem: "com.stuwang.Torrential", category: "TaskMonitor")
    private var pollTask: Task<Void, Never>?
    private weak var client: Aria2Client?
    private var modelContainer: ModelContainer?

    public private(set) var isPolling: Bool = false
    private var lastKnownGids: Set<String> = []

    public init() {}

    public func start(client: Aria2Client, modelContainer: ModelContainer, interval: TimeInterval = 1.0) {
        self.client = client
        self.modelContainer = modelContainer
        isPolling = true
        pollTask?.cancel()
        pollTask = Task { [weak self] in
            guard let self else { return }
            while !Task.isCancelled {
                await self.sync()
                try? await Task.sleep(nanoseconds: UInt64(interval * 1_000_000_000))
            }
        }
    }

    public func stop() {
        isPolling = false
        pollTask?.cancel()
        pollTask = nil
        client = nil
        modelContainer = nil
    }

    private func sync() async {
        guard let client = client, let container = modelContainer else { return }

        do {
            let result = try await client.syncAll()
            let context = ModelContext(container)

            // Mark all known tasks as absent initially
            var currentGids = Set<String>()

            // Upsert active tasks
            for status in result.active {
                currentGids.insert(status.gid)
                upsertTask(status: status, context: context)
            }

            // Upsert waiting tasks
            for status in result.waiting {
                currentGids.insert(status.gid)
                upsertTask(status: status, context: context)
            }

            // Keep stopped tasks in DB for reference
            for status in result.stopped {
                currentGids.insert(status.gid)
                upsertTask(status: status, context: context)
            }

            // Remove tasks no longer known to aria2
            let removedGids = lastKnownGids.subtracting(currentGids)
            if !removedGids.isEmpty {
                try removeTasks(gids: removedGids, context: context)
            }
            lastKnownGids = currentGids

            try context.save()

            await MainActor.run {
                NotificationCenter.default.post(
                    name: .tasksDidChange,
                    object: nil
                )
            }
        } catch {
            logger.warning("Task sync failed: \(error.localizedDescription)")
        }
    }

    private func upsertTask(status: Aria2TaskStatus, context: ModelContext) {
        let descriptor = FetchDescriptor<DownloadTask>(predicate: #Predicate { $0.gid == status.gid })
        let existing = try? context.fetch(descriptor).first

        if let task = existing {
            task.applyStatus(status)
        } else {
            let task = DownloadTask(gid: status.gid, uris: [], name: status.bittorrent?.info?.name)
            task.applyStatus(status)
            context.insert(task)
        }
    }

    private func removeTasks(gids: Set<String>, context: ModelContext) throws {
        var removedNames: [String] = []
        for gid in gids {
            let descriptor = FetchDescriptor<DownloadTask>(predicate: #Predicate { $0.gid == gid })
            if let task = try context.fetch(descriptor).first {
                removedNames.append(task.displayName)
                context.delete(task)
            }
        }

        if !removedNames.isEmpty {
            logger.info("Removed tasks: \(removedNames.joined(separator: ", "))")
        }
    }
}
