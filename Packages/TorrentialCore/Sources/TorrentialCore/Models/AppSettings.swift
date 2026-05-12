import Foundation
import SwiftData

@Model
public final class AppSettings {
    @Attribute(.unique) public var id: String = "singleton"

    // MARK: General
    public var downloadDir: String = DownloadTask.defaultDownloadDir
    public var maxConcurrentDownloads: Int = 5
    public var maxConnectionPerServer: Int = 16
    public var split: Int = 5
    public var seedRatioLimit: Double = 1.0
    public var seedTimeLimit: Int = 60
    public var launchAtLogin: Bool = false
    public var minimizeToTray: Bool = false
    public var notificationsEnabled: Bool = true

    // MARK: Speed Limits
    public var maxOverallDownloadLimit: Int64 = 0
    public var maxOverallUploadLimit: Int64 = 0

    // MARK: BitTorrent
    public var dhtEnabled: Bool = true
    public var pexEnabled: Bool = true
    public var lpdEnabled: Bool = true
    public var encryptionEnabled: Bool = false
    public var btListenPort: Int = 6881
    public var btMaxPeers: Int = 55
    public var btTrackerConnectTimeout: Int = 60
    public var btTrackerInterval: Int = 0
    public var btForceEncryption: Bool = false
    public var btRequireCrypto: Bool = false

    // MARK: Speed Schedule
    public var speedScheduleEnabled: Bool = false
    public var speedScheduleStartHour: Int = 1
    public var speedScheduleStartMinute: Int = 0
    public var speedScheduleEndHour: Int = 7
    public var speedScheduleEndMinute: Int = 0
    public var speedScheduleDownloadLimit: Int64 = 1024 * 1024
    public var speedScheduleUploadLimit: Int64 = 128 * 1024

    // MARK: Network
    public var rpcListenPort: Int = 6800
    public var rpcSecret: String = ""
    public var useProxy: Bool = false
    public var proxyHost: String = ""
    public var proxyPort: Int = 1080

    // MARK: RPC
    public var aria2BinaryPath: String?

    // MARK: Theme
    public var useSystemTheme: Bool = true
    public var darkMode: Bool = false
    public var accentColor: String = "blue"

    public init() {}

    public static func singleton(_ context: ModelContext) -> AppSettings {
        let descriptor = FetchDescriptor<AppSettings>()
        if let existing = try? context.fetch(descriptor).first {
            return existing
        }
        let settings = AppSettings()
        context.insert(settings)
        try? context.save()
        return settings
    }

    public var defaultDownloadPath: URL {
        URL(fileURLWithPath: downloadDir)
    }
}
