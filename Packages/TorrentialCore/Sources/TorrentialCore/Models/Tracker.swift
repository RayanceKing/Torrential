import Foundation
import SwiftData

@Model
public final class Tracker {
    public var url: String = ""
    public var status: String?
    public var seeders: Int?
    public var leechers: Int?
    public var downloaded: Int64?
    public var lastUpdated: Date?
    public var nextAnnounce: Date?
    public var parent: DownloadTask?

    public init(url: String, status: String? = nil) {
        self.url = url
        self.status = status
    }
}
