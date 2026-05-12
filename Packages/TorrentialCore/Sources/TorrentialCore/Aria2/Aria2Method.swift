import Foundation

public enum Aria2Method: Sendable {
    case addUri([String], options: [String: String])
    case addTorrent(Data, options: [String: String])
    case addMetalink(Data, options: [String: String])
    case remove(String)
    case forceRemove(String)
    case pause(String)
    case pauseAll
    case forcePause(String)
    case forcePauseAll
    case unpause(String)
    case unpauseAll
    case tellStatus(String, keys: [String]?)
    case tellActive(keys: [String]?)
    case tellWaiting(offset: Int, num: Int, keys: [String]?)
    case tellStopped(offset: Int, num: Int, keys: [String]?)
    case getOption(String)
    case changeOption(String, options: [String: String])
    case changeGlobalOption([String: String])
    case getGlobalOption
    case changePosition(String, pos: Int, how: String)
    case getUris(String)
    case getFiles(String)
    case getPeers(String)
    case getServers(String)
    case getGlobalStat
    case getVersion
    case purgeDownloadResult
    case removeDownloadResult(String)
    case getSessionInfo
    case shutdown
    case forceShutdown
    case saveSession
    case systemMulticall([Aria2MethodCall])
    case systemListMethods
    case systemListNotifications
}

extension Aria2Method {
    var methodName: String {
        switch self {
        case .addUri: return "aria2.addUri"
        case .addTorrent: return "aria2.addTorrent"
        case .addMetalink: return "aria2.addMetalink"
        case .remove: return "aria2.remove"
        case .forceRemove: return "aria2.forceRemove"
        case .pause: return "aria2.pause"
        case .pauseAll: return "aria2.pauseAll"
        case .forcePause: return "aria2.forcePause"
        case .forcePauseAll: return "aria2.forcePauseAll"
        case .unpause: return "aria2.unpause"
        case .unpauseAll: return "aria2.unpauseAll"
        case .tellStatus: return "aria2.tellStatus"
        case .tellActive: return "aria2.tellActive"
        case .tellWaiting: return "aria2.tellWaiting"
        case .tellStopped: return "aria2.tellStopped"
        case .getOption: return "aria2.getOption"
        case .changeOption: return "aria2.changeOption"
        case .changeGlobalOption: return "aria2.changeGlobalOption"
        case .getGlobalOption: return "aria2.getGlobalOption"
        case .changePosition: return "aria2.changePosition"
        case .getUris: return "aria2.getUris"
        case .getFiles: return "aria2.getFiles"
        case .getPeers: return "aria2.getPeers"
        case .getServers: return "aria2.getServers"
        case .getGlobalStat: return "aria2.getGlobalStat"
        case .getVersion: return "aria2.getVersion"
        case .purgeDownloadResult: return "aria2.purgeDownloadResult"
        case .removeDownloadResult: return "aria2.removeDownloadResult"
        case .getSessionInfo: return "aria2.getSessionInfo"
        case .shutdown: return "aria2.shutdown"
        case .forceShutdown: return "aria2.forceShutdown"
        case .saveSession: return "aria2.saveSession"
        case .systemMulticall: return "system.multicall"
        case .systemListMethods: return "system.listMethods"
        case .systemListNotifications: return "system.listNotifications"
        }
    }

    var params: [JSONValue] {
        switch self {
        case .addUri(let uris, let options):
            return [.array(uris.map(JSONValue.string)), .dict(options.mapValues(JSONValue.string))]
        case .addTorrent(let data, let options):
            return [.string(data.base64EncodedString()), .dict(options.mapValues(JSONValue.string))]
        case .addMetalink(let data, let options):
            return [.string(data.base64EncodedString()), .dict(options.mapValues(JSONValue.string))]
        case .remove(let gid): return [.string(gid)]
        case .forceRemove(let gid): return [.string(gid)]
        case .pause(let gid): return [.string(gid)]
        case .pauseAll: return []
        case .forcePause(let gid): return [.string(gid)]
        case .forcePauseAll: return []
        case .unpause(let gid): return [.string(gid)]
        case .unpauseAll: return []
        case .tellStatus(let gid, let keys):
            if let keys = keys { return [.string(gid), .array(keys.map(JSONValue.string))] }
            return [.string(gid)]
        case .tellActive(let keys):
            if let keys = keys { return [.array(keys.map(JSONValue.string))] }
            return []
        case .tellWaiting(let offset, let num, let keys):
            if let keys = keys { return [.int(offset), .int(num), .array(keys.map(JSONValue.string))] }
            return [.int(offset), .int(num)]
        case .tellStopped(let offset, let num, let keys):
            if let keys = keys { return [.int(offset), .int(num), .array(keys.map(JSONValue.string))] }
            return [.int(offset), .int(num)]
        case .getOption(let gid): return [.string(gid)]
        case .changeOption(let gid, let options):
            return [.string(gid), .dict(options.mapValues(JSONValue.string))]
        case .changeGlobalOption(let options):
            return [.dict(options.mapValues(JSONValue.string))]
        case .getGlobalOption: return []
        case .changePosition(let gid, let pos, let how):
            return [.string(gid), .int(pos), .string(how)]
        case .getUris(let gid): return [.string(gid)]
        case .getFiles(let gid): return [.string(gid)]
        case .getPeers(let gid): return [.string(gid)]
        case .getServers(let gid): return [.string(gid)]
        case .getGlobalStat: return []
        case .getVersion: return []
        case .purgeDownloadResult: return []
        case .removeDownloadResult(let gid): return [.string(gid)]
        case .getSessionInfo: return []
        case .shutdown: return []
        case .forceShutdown: return []
        case .saveSession: return []
        case .systemMulticall(let calls):
            return [.array(calls.map { $0.toJSONValue() })]
        case .systemListMethods: return []
        case .systemListNotifications: return []
        }
    }
}

public struct Aria2MethodCall: Sendable {
    public let methodName: String
    public let params: [JSONValue]

    public init(method: Aria2Method) {
        self.methodName = method.methodName
        var p = method.params
        p.insert(.string("token:PLACEHOLDER"), at: 0)
        self.params = p
    }

    func toJSONValue() -> JSONValue {
        .dict([
            "methodName": .string(methodName),
            "params": .array(params),
        ])
    }
}
