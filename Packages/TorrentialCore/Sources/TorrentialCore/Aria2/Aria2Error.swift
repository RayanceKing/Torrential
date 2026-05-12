import Foundation

public enum Aria2ClientError: Error, Sendable {
    case notRunning
    case connectionRefused
    case httpError(code: Int)
    case rpcError(code: Int, message: String)
    case decodingError(String)
    case timeout
    case unexpectedResponse
}

extension Aria2ClientError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .notRunning:
            return "Aria2 engine is not running"
        case .connectionRefused:
            return "Cannot connect to aria2 — is it running?"
        case .httpError(let code):
            return "HTTP error \(code)"
        case .rpcError(let code, let message):
            return "Aria2 error \(code): \(message)"
        case .decodingError(let detail):
            return "Failed to decode response: \(detail)"
        case .timeout:
            return "Aria2 request timed out"
        case .unexpectedResponse:
            return "Unexpected response from aria2"
        }
    }
}
