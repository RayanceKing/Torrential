import Foundation
import OSLog

public actor SpeedScheduler {
    private let logger = Logger(subsystem: "com.stuwang.Torrential", category: "SpeedScheduler")
    private var pollTask: Task<Void, Never>?
    private weak var client: Aria2Client?

    public private(set) var isActive: Bool = false

    public init() {}

    public func start(client: Aria2Client) {
        self.client = client
        isActive = true
        pollTask?.cancel()
        pollTask = Task { [weak self] in
            guard let self else { return }
            while !Task.isCancelled {
                await self.evaluate()
                try? await Task.sleep(nanoseconds: 60_000_000_000)
            }
        }
    }

    public func stop() {
        isActive = false
        pollTask?.cancel()
        pollTask = nil
        client = nil
    }

    private func evaluate() async {
        // Check settings for speed schedule
        // For now, this is a framework — actual settings integration comes with AppCoordinator
    }

    public func applySchedule(_ config: EngineConfiguration) async {
        guard let client = client, config.speedScheduleEnabled else { return }

        let now = Date()
        let calendar = Calendar.current
        let currentMinutes = calendar.component(.hour, from: now) * 60 + calendar.component(.minute, from: now)
        let startMinutes = config.speedScheduleStartHour * 60 + config.speedScheduleStartMinute
        let endMinutes = config.speedScheduleEndHour * 60 + config.speedScheduleEndMinute

        let inSchedule: Bool
        if startMinutes <= endMinutes {
            inSchedule = currentMinutes >= startMinutes && currentMinutes < endMinutes
        } else {
            inSchedule = currentMinutes >= startMinutes || currentMinutes < endMinutes
        }

        if inSchedule {
            var options: [String: String] = [:]
            options["max-overall-download-limit"] = "\(config.speedScheduleDownloadLimit)"
            options["max-overall-upload-limit"] = "\(config.speedScheduleUploadLimit)"
            _ = try? await client.changeGlobalOption(options)
        } else {
            var options: [String: String] = [:]
            if config.maxOverallDownloadLimit > 0 {
                options["max-overall-download-limit"] = "\(config.maxOverallDownloadLimit)"
            } else {
                options["max-overall-download-limit"] = "0"
            }
            if config.maxOverallUploadLimit > 0 {
                options["max-overall-upload-limit"] = "\(config.maxOverallUploadLimit)"
            } else {
                options["max-overall-upload-limit"] = "0"
            }
            _ = try? await client.changeGlobalOption(options)
        }
    }
}
