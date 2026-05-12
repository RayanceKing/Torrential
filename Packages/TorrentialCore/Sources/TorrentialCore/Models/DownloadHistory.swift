import Foundation
import SwiftData

@Model
public final class DownloadHistory {
    public var gid: String = ""
    public var name: String = ""
    public var totalLength: Int64 = 0
    public var completedAt: Date = Date()
    public var uris: [String] = []
    public var infoHash: String?

    public init(gid: String, name: String, totalLength: Int64, uris: [String] = [], infoHash: String? = nil) {
        self.gid = gid
        self.name = name
        self.totalLength = totalLength
        self.uris = uris
        self.infoHash = infoHash
        self.completedAt = Date()
    }
}
