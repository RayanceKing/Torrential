import Foundation

#if canImport(UserNotifications)
import UserNotifications
#endif

public actor NotificationService {
    private var isAuthorized: Bool = false

    public init() {}

    public func requestPermission() async -> Bool {
        #if canImport(UserNotifications)
        do {
            let granted = try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound, .badge])
            isAuthorized = granted
            return granted
        } catch {
            return false
        }
        #else
        return false
        #endif
    }

    public func notifyDownloadComplete(name: String) async {
        #if canImport(UserNotifications)
        guard isAuthorized else { return }
        let content = UNMutableNotificationContent()
        content.title = "Download Complete"
        content.body = name
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: "completion-\(Date().timeIntervalSince1970)",
            content: content,
            trigger: nil
        )

        try? await UNUserNotificationCenter.current().add(request)
        #endif
    }

    public func notifyError(name: String, error: String) async {
        #if canImport(UserNotifications)
        guard isAuthorized else { return }
        let content = UNMutableNotificationContent()
        content.title = "Download Error"
        content.body = "\(name): \(error)"
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: "error-\(Date().timeIntervalSince1970)",
            content: content,
            trigger: nil
        )

        try? await UNUserNotificationCenter.current().add(request)
        #endif
    }

    public func notifyEngineCrashed() async {
        #if canImport(UserNotifications)
        guard isAuthorized else { return }
        let content = UNMutableNotificationContent()
        content.title = "Engine Crashed"
        content.body = "The download engine has stopped unexpectedly. Restarting..."
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: "engine-crash-\(Date().timeIntervalSince1970)",
            content: content,
            trigger: nil
        )

        try? await UNUserNotificationCenter.current().add(request)
        #endif
    }
}
