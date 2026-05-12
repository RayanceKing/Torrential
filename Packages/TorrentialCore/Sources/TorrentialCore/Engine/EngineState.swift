import Foundation

public enum EngineState: String, Codable, Sendable {
    case stopped
    case starting
    case running
    case stopping
    case crashed
}

public struct EngineInfo: Sendable {
    public let state: EngineState
    public let port: Int
    public let pid: Int32?
    public let version: String?
    public let startedAt: Date?

    public init(state: EngineState, port: Int = 0, pid: Int32? = nil, version: String? = nil, startedAt: Date? = nil) {
        self.state = state
        self.port = port
        self.pid = pid
        self.version = version
        self.startedAt = startedAt
    }

    public var isRunning: Bool { state == .running }
    public var isStopped: Bool { state == .stopped || state == .crashed }
}

extension Notification.Name {
    public static let engineStateDidChange = Notification.Name("engineStateDidChange")
    public static let engineCrashed = Notification.Name("engineCrashed")
    public static let engineStarted = Notification.Name("engineStarted")
    public static let engineStopped = Notification.Name("engineStopped")
}
