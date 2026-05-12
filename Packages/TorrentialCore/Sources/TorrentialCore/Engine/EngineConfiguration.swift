import Foundation

/// Sendable snapshot of settings for passing between actors.
public struct EngineConfiguration: Sendable {
    public let downloadDir: String
    public let maxConcurrentDownloads: Int
    public let maxConnectionPerServer: Int
    public let split: Int
    public let maxOverallDownloadLimit: Int64
    public let maxOverallUploadLimit: Int64
    public let dhtEnabled: Bool
    public let pexEnabled: Bool
    public let lpdEnabled: Bool
    public let encryptionEnabled: Bool
    public let btListenPort: Int
    public let btMaxPeers: Int
    public let seedRatioLimit: Double
    public let seedTimeLimit: Int
    public let rpcSecret: String

    // Speed schedule
    public let speedScheduleEnabled: Bool
    public let speedScheduleStartHour: Int
    public let speedScheduleStartMinute: Int
    public let speedScheduleEndHour: Int
    public let speedScheduleEndMinute: Int
    public let speedScheduleDownloadLimit: Int64
    public let speedScheduleUploadLimit: Int64

    public init(from settings: AppSettings) {
        self.downloadDir = settings.downloadDir
        self.maxConcurrentDownloads = settings.maxConcurrentDownloads
        self.maxConnectionPerServer = settings.maxConnectionPerServer
        self.split = settings.split
        self.maxOverallDownloadLimit = settings.maxOverallDownloadLimit
        self.maxOverallUploadLimit = settings.maxOverallUploadLimit
        self.dhtEnabled = settings.dhtEnabled
        self.pexEnabled = settings.pexEnabled
        self.lpdEnabled = settings.lpdEnabled
        self.encryptionEnabled = settings.encryptionEnabled
        self.btListenPort = settings.btListenPort
        self.btMaxPeers = settings.btMaxPeers
        self.seedRatioLimit = settings.seedRatioLimit
        self.seedTimeLimit = settings.seedTimeLimit
        self.rpcSecret = settings.rpcSecret
        self.speedScheduleEnabled = settings.speedScheduleEnabled
        self.speedScheduleStartHour = settings.speedScheduleStartHour
        self.speedScheduleStartMinute = settings.speedScheduleStartMinute
        self.speedScheduleEndHour = settings.speedScheduleEndHour
        self.speedScheduleEndMinute = settings.speedScheduleEndMinute
        self.speedScheduleDownloadLimit = settings.speedScheduleDownloadLimit
        self.speedScheduleUploadLimit = settings.speedScheduleUploadLimit
    }

    public init() {
        self.downloadDir = DownloadTask.defaultDownloadDir
        self.maxConcurrentDownloads = 5
        self.maxConnectionPerServer = 16
        self.split = 5
        self.maxOverallDownloadLimit = 0
        self.maxOverallUploadLimit = 0
        self.dhtEnabled = true
        self.pexEnabled = true
        self.lpdEnabled = true
        self.encryptionEnabled = false
        self.btListenPort = 6881
        self.btMaxPeers = 55
        self.seedRatioLimit = 1.0
        self.seedTimeLimit = 60
        self.rpcSecret = ""
        self.speedScheduleEnabled = false
        self.speedScheduleStartHour = 1
        self.speedScheduleStartMinute = 0
        self.speedScheduleEndHour = 7
        self.speedScheduleEndMinute = 0
        self.speedScheduleDownloadLimit = 1024 * 1024
        self.speedScheduleUploadLimit = 128 * 1024
    }
}
