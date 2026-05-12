import Foundation

public actor Aria2Client {
    private let baseURL: URL
    private let secret: String
    private let session: URLSession
    private var requestId: Int = 0
    private let timeout: TimeInterval

    public init(host: String = "127.0.0.1", port: Int, secret: String, timeout: TimeInterval = 10) {
        self.baseURL = URL(string: "http://\(host):\(port)/jsonrpc")!
        self.secret = secret
        self.timeout = timeout

        let config = URLSessionConfiguration.ephemeral
        config.timeoutIntervalForRequest = timeout
        config.timeoutIntervalForResource = timeout
        config.httpMaximumConnectionsPerHost = 1
        config.waitsForConnectivity = false
        self.session = URLSession(configuration: config)
    }

    // MARK: - Next ID

    private func nextId() -> String {
        requestId += 1
        return "torrential-\(requestId)"
    }

    // MARK: - Inject Secret

    private func injectSecret(_ params: [JSONValue]) -> [JSONValue] {
        var p = params
        p.insert(.string("token:\(secret)"), at: 0)
        return p
    }

    // MARK: - Send

    private func send<T: Decodable & Sendable>(method: String, params: [JSONValue]) async throws -> T {
        let request = Aria2Request(id: nextId(), method: method, params: injectSecret(params))
        let body = try JSONEncoder().encode(request)

        var urlRequest = URLRequest(url: baseURL)
        urlRequest.httpMethod = "POST"
        urlRequest.httpBody = body
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: urlRequest)
        } catch let error as URLError {
            switch error.code {
            case .cannotConnectToHost, .networkConnectionLost:
                throw Aria2ClientError.connectionRefused
            case .timedOut:
                throw Aria2ClientError.timeout
            default:
                throw Aria2ClientError.connectionRefused
            }
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw Aria2ClientError.unexpectedResponse
        }

        guard httpResponse.statusCode == 200 else {
            throw Aria2ClientError.httpError(code: httpResponse.statusCode)
        }

        let decoded: Aria2Response<T>
        do {
            decoded = try JSONDecoder().decode(Aria2Response<T>.self, from: data)
        } catch {
            throw Aria2ClientError.decodingError(error.localizedDescription)
        }

        if let rpcErr = decoded.error {
            throw Aria2ClientError.rpcError(code: rpcErr.code, message: rpcErr.message)
        }

        guard let result = decoded.result else {
            throw Aria2ClientError.unexpectedResponse
        }

        return result
    }

    // MARK: - Send Batch

    private func sendBatch(calls: [Aria2MethodCall]) async throws -> [JSONValue] {
        var requests: [Aria2Request] = []
        for call in calls {
            var params = call.params
            // Replace PLACEHOLDER with actual secret token
            if case .string(let token) = params.first, token.hasPrefix("token:PLACEHOLDER") {
                params[0] = .string("token:\(secret)")
            }
            let req = Aria2Request(id: nextId(), method: call.methodName, params: params)
            requests.append(req)
        }

        let body = try JSONEncoder().encode(requests)

        var urlRequest = URLRequest(url: baseURL)
        urlRequest.httpMethod = "POST"
        urlRequest.httpBody = body
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let data: Data
        do {
            (data, _) = try await session.data(for: urlRequest)
        } catch let error as URLError {
            switch error.code {
            case .cannotConnectToHost, .networkConnectionLost:
                throw Aria2ClientError.connectionRefused
            case .timedOut:
                throw Aria2ClientError.timeout
            default:
                throw Aria2ClientError.connectionRefused
            }
        }

        let decoded: Aria2BatchResponse
        do {
            decoded = try JSONDecoder().decode(Aria2BatchResponse.self, from: data)
        } catch {
            throw Aria2ClientError.decodingError(error.localizedDescription)
        }

        return decoded.map { $0.result ?? .null }
    }

    // MARK: - Convenience Methods

    public func addUri(_ uris: [String], options: [String: String] = [:]) async throws -> String {
        try await send(method: "aria2.addUri", params: [.array(uris.map(JSONValue.string)), .dict(options.mapValues(JSONValue.string))])
    }

    public func addTorrent(_ torrentData: Data, options: [String: String] = [:]) async throws -> String {
        try await send(method: "aria2.addTorrent", params: [.string(torrentData.base64EncodedString()), .dict(options.mapValues(JSONValue.string))])
    }

    public func remove(_ gid: String) async throws -> String {
        try await send(method: "aria2.remove", params: [.string(gid)])
    }

    public func forceRemove(_ gid: String) async throws -> String {
        try await send(method: "aria2.forceRemove", params: [.string(gid)])
    }

    public func pause(_ gid: String) async throws -> [String: String]? {
        let result: [String: String]? = try? await send(method: "aria2.pause", params: [.string(gid)])
        return result
    }

    public func pauseAll() async throws -> String {
        try await send(method: "aria2.pauseAll", params: [])
    }

    public func unpause(_ gid: String) async throws -> String {
        try await send(method: "aria2.unpause", params: [.string(gid)])
    }

    public func unpauseAll() async throws -> String {
        try await send(method: "aria2.unpauseAll", params: [])
    }

    public func tellStatus(_ gid: String, keys: [String]? = nil) async throws -> Aria2TaskStatus {
        if let keys = keys {
            return try await send(method: "aria2.tellStatus", params: [.string(gid), .array(keys.map(JSONValue.string))])
        }
        return try await send(method: "aria2.tellStatus", params: [.string(gid)])
    }

    public func tellActive(keys: [String]? = nil) async throws -> [Aria2TaskStatus] {
        if let keys = keys {
            return try await send(method: "aria2.tellActive", params: [.array(keys.map(JSONValue.string))])
        }
        return try await send(method: "aria2.tellActive", params: [])
    }

    public func tellWaiting(offset: Int = 0, num: Int = 100, keys: [String]? = nil) async throws -> [Aria2TaskStatus] {
        if let keys = keys {
            return try await send(method: "aria2.tellWaiting", params: [.int(offset), .int(num), .array(keys.map(JSONValue.string))])
        }
        return try await send(method: "aria2.tellWaiting", params: [.int(offset), .int(num)])
    }

    public func tellStopped(offset: Int = 0, num: Int = 100, keys: [String]? = nil) async throws -> [Aria2TaskStatus] {
        if let keys = keys {
            return try await send(method: "aria2.tellStopped", params: [.int(offset), .int(num), .array(keys.map(JSONValue.string))])
        }
        return try await send(method: "aria2.tellStopped", params: [.int(offset), .int(num)])
    }

    public func getGlobalStat() async throws -> Aria2GlobalStat {
        try await send(method: "aria2.getGlobalStat", params: [])
    }

    public func getVersion() async throws -> Aria2VersionInfo {
        try await send(method: "aria2.getVersion", params: [])
    }

    public func changeOption(_ gid: String, options: [String: String]) async throws -> String {
        try await send(method: "aria2.changeOption", params: [.string(gid), .dict(options.mapValues(JSONValue.string))])
    }

    public func changeGlobalOption(_ options: [String: String]) async throws -> String {
        try await send(method: "aria2.changeGlobalOption", params: [.dict(options.mapValues(JSONValue.string))])
    }

    public func getFiles(_ gid: String) async throws -> [Aria2FileInfo] {
        try await send(method: "aria2.getFiles", params: [.string(gid)])
    }

    public func getPeers(_ gid: String) async throws -> [Aria2PeerInfo] {
        try await send(method: "aria2.getPeers", params: [.string(gid)])
    }

    public func getServers(_ gid: String) async throws -> [Aria2ServerInfo] {
        try await send(method: "aria2.getServers", params: [.string(gid)])
    }

    public func shutdown(force: Bool = false) async throws -> String {
        if force {
            return try await send(method: "aria2.forceShutdown", params: [])
        }
        return try await send(method: "aria2.shutdown", params: [])
    }

    public func saveSession() async throws -> String {
        try await send(method: "aria2.saveSession", params: [])
    }

    public func changePosition(_ gid: String, pos: Int, how: String = "POS_SET") async throws -> Int {
        try await send(method: "aria2.changePosition", params: [.string(gid), .int(pos), .string(how)])
    }

    // MARK: - Batch Operations

    public struct SyncResult: Sendable {
        public let active: [Aria2TaskStatus]
        public let waiting: [Aria2TaskStatus]
        public let stopped: [Aria2TaskStatus]
        public let globalStat: Aria2GlobalStat

        public var allTasks: [Aria2TaskStatus] { active + waiting + stopped }
    }

    public func syncAll(activeKeys: [String]? = nil) async throws -> SyncResult {
        let commonKeys: [String]? = activeKeys ?? [
            "gid", "status", "totalLength", "completedLength", "downloadSpeed",
            "uploadSpeed", "connections", "numSeeders", "seeder", "files",
            "bittorrent", "infoHash", "dir", "errorCode", "errorMessage",
            "uploadLength", "pieceLength", "numPieces",
        ]

        let calls: [Aria2MethodCall] = [
            Aria2MethodCall(method: .tellActive(keys: commonKeys)),
            Aria2MethodCall(method: .tellWaiting(offset: 0, num: 100, keys: commonKeys)),
            Aria2MethodCall(method: .tellStopped(offset: 0, num: 100, keys: commonKeys)),
            Aria2MethodCall(method: .getGlobalStat),
        ]

        let results = try await sendBatch(calls: calls)
        guard results.count == 4 else {
            throw Aria2ClientError.unexpectedResponse
        }

        let decoder = JSONDecoder()
        let activeData = try JSONEncoder().encode(results[0])
        let waitingData = try JSONEncoder().encode(results[1])
        let stoppedData = try JSONEncoder().encode(results[2])
        let statData = try JSONEncoder().encode(results[3])

        let active = try decoder.decode([Aria2TaskStatus].self, from: activeData)
        let waiting = try decoder.decode([Aria2TaskStatus].self, from: waitingData)
        let stopped = try decoder.decode([Aria2TaskStatus].self, from: stoppedData)
        let stat = try decoder.decode(Aria2GlobalStat.self, from: statData)

        return SyncResult(active: active, waiting: waiting, stopped: stopped, globalStat: stat)
    }

    // MARK: - Ping (health check)

    public func ping() async -> Bool {
        do {
            let _: Aria2VersionInfo = try await getVersion()
            return true
        } catch {
            return false
        }
    }
}
