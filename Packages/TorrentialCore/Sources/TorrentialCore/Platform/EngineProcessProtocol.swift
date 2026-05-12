import Foundation

public protocol EngineProcessProtocol: AnyObject, Sendable {
    var pid: Int32 { get }
    var isRunning: Bool { get }
    var terminationHandler: (@Sendable (EngineProcessProtocol) -> Void)? { get set }
    var stdoutPipe: Pipe { get }
    var stderrPipe: Pipe { get }

    func setExecutable(_ url: URL)
    func setArguments(_ args: [String])
    func launch() throws
    func terminate()
    func waitUntilExit()
}

#if os(macOS) || os(Linux)
import class Foundation.Process

public final class EngineProcess: EngineProcessProtocol, @unchecked Sendable {
    private let process = Process()

    public var pid: Int32 { process.processIdentifier }
    public var isRunning: Bool { process.isRunning }

    public var terminationHandler: (@Sendable (EngineProcessProtocol) -> Void)? {
        didSet {
            process.terminationHandler = { [weak self] process in
                guard let self else { return }
                self.terminationHandler?(self)
            }
        }
    }

    public let stdoutPipe = Pipe()
    public let stderrPipe = Pipe()

    public init() {}

    public func setExecutable(_ url: URL) {
        process.executableURL = url
    }

    public func setArguments(_ args: [String]) {
        process.arguments = args
    }

    public func launch() throws {
        process.standardOutput = stdoutPipe
        process.standardError = stderrPipe
        try process.run()
    }

    public func terminate() {
        process.terminate()
    }

    public func waitUntilExit() {
        process.waitUntilExit()
    }
}
#endif
