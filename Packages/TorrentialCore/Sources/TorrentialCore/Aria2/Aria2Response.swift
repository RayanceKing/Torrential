import Foundation

// MARK: - JSON-RPC Request

public struct Aria2Request: Sendable {
    public let jsonrpc: String = "2.0"
    public let id: String
    public let method: String
    public let params: [JSONValue]

    public init(id: String = UUID().uuidString, method: String, params: [JSONValue]) {
        self.id = id
        self.method = method
        self.params = params
    }
}

extension Aria2Request: Encodable {
    enum CodingKeys: String, CodingKey {
        case jsonrpc, id, method, params
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(jsonrpc, forKey: .jsonrpc)
        try container.encode(id, forKey: .id)
        try container.encode(method, forKey: .method)
        try container.encode(params, forKey: .params)
    }
}

// MARK: - JSON-RPC Response

public struct Aria2Response<T: Decodable & Sendable>: Sendable {
    public let jsonrpc: String
    public let id: String?
    public let result: T?
    public let error: Aria2RPCError?

    public var isSuccess: Bool { error == nil && result != nil }
}

extension Aria2Response: Decodable {
    enum CodingKeys: String, CodingKey {
        case jsonrpc, id, result, error
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        jsonrpc = try container.decode(String.self, forKey: .jsonrpc)
        id = try container.decodeIfPresent(String.self, forKey: .id)
        error = try container.decodeIfPresent(Aria2RPCError.self, forKey: .error)
        if error == nil {
            result = try container.decodeIfPresent(T.self, forKey: .result)
        } else {
            result = nil
        }
    }
}

// MARK: - Untyped Response (for multicall)

public struct Aria2UntypedResponse: Sendable {
    public let jsonrpc: String
    public let id: String?
    public let result: JSONValue?
    public let error: Aria2RPCError?

    public var isSuccess: Bool { error == nil }
}

extension Aria2UntypedResponse: Decodable {
    enum CodingKeys: String, CodingKey {
        case jsonrpc, id, result, error
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        jsonrpc = try container.decode(String.self, forKey: .jsonrpc)
        id = try container.decodeIfPresent(String.self, forKey: .id)
        error = try container.decodeIfPresent(Aria2RPCError.self, forKey: .error)
        result = try container.decodeIfPresent(JSONValue.self, forKey: .result)
    }
}

// MARK: - RPC Error

public struct Aria2RPCError: Sendable, Decodable {
    public let code: Int
    public let message: String
}

// MARK: - Batch Response (for multicall)

public typealias Aria2BatchResponse = [Aria2UntypedResponse]
