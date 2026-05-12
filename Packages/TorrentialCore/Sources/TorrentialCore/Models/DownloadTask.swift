import Foundation
import SwiftData

@Model
public final class DownloadTask {
    @Attribute(.unique) public var gid: String = ""
    public var uris: [String] = []
    public var statusRaw: String = DownloadStatus.unknown.rawValue
    public var name: String?
    public var totalLength: Int64 = 0
    public var completedLength: Int64 = 0
    public var uploadLength: Int64 = 0
    public var downloadSpeed: Int64 = 0
    public var uploadSpeed: Int64 = 0
    public var connections: Int = 0
    public var infoHash: String?
    public var magnetURI: String?
    public var dir: String = ""
    public var errorCode: String?
    public var errorMessage: String?
    public var numSeeders: Int = 0
    public var isSeeder: Bool = false
    public var pieceLength: Int64 = 0
    public var numPieces: Int = 0
    public var addedAt: Date = Date()
    public var completedAt: Date?

    @Relationship(deleteRule: .cascade) public var files: [TaskFile] = []
    @Relationship(deleteRule: .cascade) public var trackers: [Tracker] = []

    public var status: DownloadStatus {
        get { DownloadStatus(rawValue: statusRaw) ?? .unknown }
        set { statusRaw = newValue.rawValue }
    }

    public var progress: Double {
        guard totalLength > 0 else { return 0 }
        return Double(completedLength) / Double(totalLength)
    }

    public var etaSeconds: TimeInterval? {
        guard downloadSpeed > 0, totalLength > completedLength else { return nil }
        let remaining = totalLength - completedLength
        return Double(remaining) / Double(downloadSpeed)
    }

    public var formattedTotalLength: String {
        ByteCountFormatter.string(fromByteCount: totalLength, countStyle: .file)
    }

    public var formattedDownloadSpeed: String {
        let formatter = ByteCountFormatter()
        formatter.countStyle = .file
        return formatter.string(fromByteCount: downloadSpeed) + "/s"
    }

    public var formattedUploadSpeed: String {
        let formatter = ByteCountFormatter()
        formatter.countStyle = .file
        return formatter.string(fromByteCount: uploadSpeed) + "/s"
    }

    public var displayName: String {
        if let name = name, !name.isEmpty { return name }
        if let hash = infoHash { return String(hash.prefix(12)) }
        return gid
    }

    public init(gid: String, uris: [String] = [], name: String? = nil, dir: String = DownloadTask.defaultDownloadDir) {
        self.gid = gid
        self.uris = uris
        self.name = name
        self.dir = dir
    }

    public static var defaultDownloadDir: String {
        let paths = FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask)
        return paths.first?.path ?? NSHomeDirectory() + "/Downloads"
    }

    public func applyStatus(_ status: Aria2TaskStatus) {
        if let s = status.status { statusRaw = s }
        name = status.bittorrent?.info?.name ?? name
        totalLength = status.totalLengthInt
        completedLength = status.completedLengthInt
        uploadLength = Int64(status.uploadLength ?? "0") ?? 0
        downloadSpeed = status.downloadSpeedInt
        uploadSpeed = status.uploadSpeedInt
        connections = status.connectionsInt
        numSeeders = status.numSeedersInt
        isSeeder = status.isSeeder
        infoHash = status.infoHash ?? infoHash
        dir = status.dir ?? dir
        errorCode = status.errorCode
        errorMessage = status.errorMessage

        if let btFiles = status.files {
            var updatedFiles: [TaskFile] = []
            for f in btFiles {
                let tf = TaskFile(
                    index: f.indexInt,
                    path: f.path,
                    length: f.lengthInt,
                    completedLength: f.completedLengthInt,
                    selected: f.isSelected
                )
                updatedFiles.append(tf)
            }
            if !updatedFiles.isEmpty { files = updatedFiles }
        }
    }
}
