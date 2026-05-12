import SwiftUI
import TorrentialCore
import TorrentialUI

struct PreferencesView: View {
    @Environment(AppCoordinator.self) private var coordinator

    enum PrefTab: String, CaseIterable {
        case general
        case downloads
        case bitTorrent = "bittorrent"
        case network
        case advanced

        var label: String {
            switch self {
            case .general: return "General"
            case .downloads: return "Downloads"
            case .bitTorrent: return "BitTorrent"
            case .network: return "Network"
            case .advanced: return "Advanced"
            }
        }
    }

    @State private var selectedTab: PrefTab = .general

    var body: some View {
        TabView(selection: $selectedTab) {
            GeneralPrefs()
                .tabItem { Label("General", systemImage: "gearshape") }
                .tag(PrefTab.general)

            DownloadsPrefs()
                .tabItem { Label("Downloads", systemImage: "arrow.down.circle") }
                .tag(PrefTab.downloads)

            BitTorrentPrefs()
                .tabItem { Label("BitTorrent", systemImage: "network") }
                .tag(PrefTab.bitTorrent)

            NetworkPrefs()
                .tabItem { Label("Network", systemImage: "globe") }
                .tag(PrefTab.network)

            AdvancedPrefs()
                .tabItem { Label("Advanced", systemImage: "wrench") }
                .tag(PrefTab.advanced)
        }
        .padding(32)
    }
}

// MARK: - General

struct GeneralPrefs: View {
    @Environment(AppCoordinator.self) private var coordinator

    var body: some View {
        Form {
            Section {
                Toggle("Launch at Login", isOn: Binding(
                    get: { coordinator.settings.launchAtLogin },
                    set: { coordinator.settings.launchAtLogin = $0 }
                ))
                Toggle("Minimize to Tray", isOn: Binding(
                    get: { coordinator.settings.minimizeToTray },
                    set: { coordinator.settings.minimizeToTray = $0 }
                ))
                Toggle("Enable Notifications", isOn: Binding(
                    get: { coordinator.settings.notificationsEnabled },
                    set: { coordinator.settings.notificationsEnabled = $0 }
                ))
            }
        }
        .formStyle(.grouped)
    }
}

// MARK: - Downloads

struct DownloadsPrefs: View {
    @Environment(AppCoordinator.self) private var coordinator

    var body: some View {
        Form {
            Section("Download Directory") {
                HStack {
                    TextField("Path", text: Binding(
                        get: { coordinator.settings.downloadDir },
                        set: { coordinator.settings.downloadDir = $0 }
                    ))
                    Button("Choose...") {
                        let panel = NSOpenPanel()
                        panel.canChooseDirectories = true
                        panel.canChooseFiles = false
                        guard panel.runModal() == .OK, let url = panel.url else { return }
                        coordinator.settings.downloadDir = url.path
                    }
                }
            }

            Section("Concurrency") {
                Stepper("Max Concurrent: \(coordinator.settings.maxConcurrentDownloads)", value: Binding(
                    get: { coordinator.settings.maxConcurrentDownloads },
                    set: { coordinator.settings.maxConcurrentDownloads = $0 }
                ), in: 1...20)
                Stepper("Max Per Server: \(coordinator.settings.maxConnectionPerServer)", value: Binding(
                    get: { coordinator.settings.maxConnectionPerServer },
                    set: { coordinator.settings.maxConnectionPerServer = $0 }
                ), in: 1...32)
                Stepper("Split: \(coordinator.settings.split)", value: Binding(
                    get: { coordinator.settings.split },
                    set: { coordinator.settings.split = $0 }
                ), in: 1...16)
            }

            Section("Seeding") {
                HStack {
                    Text("Seed Ratio:")
                    TextField("", value: Binding(
                        get: { coordinator.settings.seedRatioLimit },
                        set: { coordinator.settings.seedRatioLimit = $0 }
                    ), format: .number)
                    .frame(width: 60)
                }
                Stepper("Seed Time: \(coordinator.settings.seedTimeLimit) min", value: Binding(
                    get: { coordinator.settings.seedTimeLimit },
                    set: { coordinator.settings.seedTimeLimit = $0 }
                ), in: 0...1440, step: 5)
            }
        }
        .formStyle(.grouped)
    }
}

// MARK: - BitTorrent

struct BitTorrentPrefs: View {
    @Environment(AppCoordinator.self) private var coordinator

    var body: some View {
        Form {
            Section("Network") {
                Toggle("Enable DHT", isOn: Binding(
                    get: { coordinator.settings.dhtEnabled },
                    set: { coordinator.settings.dhtEnabled = $0 }
                ))
                Toggle("Peer Exchange (PEX)", isOn: Binding(
                    get: { coordinator.settings.pexEnabled },
                    set: { coordinator.settings.pexEnabled = $0 }
                ))
                Toggle("Local Peer Discovery (LPD)", isOn: Binding(
                    get: { coordinator.settings.lpdEnabled },
                    set: { coordinator.settings.lpdEnabled = $0 }
                ))
            }

            Section("Privacy") {
                Toggle("Require Encryption", isOn: Binding(
                    get: { coordinator.settings.btRequireCrypto },
                    set: { coordinator.settings.btRequireCrypto = $0 }
                ))
            }

            Section("Port") {
                Stepper("Listen Port: \(coordinator.settings.btListenPort)", value: Binding(
                    get: { coordinator.settings.btListenPort },
                    set: { coordinator.settings.btListenPort = $0 }
                ), in: 1024...65535)
                Stepper("Max Peers: \(coordinator.settings.btMaxPeers)", value: Binding(
                    get: { coordinator.settings.btMaxPeers },
                    set: { coordinator.settings.btMaxPeers = $0 }
                ), in: 1...200)
            }
        }
        .formStyle(.grouped)
    }
}

// MARK: - Network

struct NetworkPrefs: View {
    @Environment(AppCoordinator.self) private var coordinator

    var body: some View {
        Form {
            Section("Speed Limits") {
                HStack {
                    Text("Download Limit:")
                    TextField("0 = unlimited", value: Binding(
                        get: { coordinator.settings.maxOverallDownloadLimit },
                        set: { coordinator.settings.maxOverallDownloadLimit = $0 }
                    ), format: .number.grouping(.never))
                    .frame(width: 120)
                    Text("B/s")
                        .foregroundStyle(.secondary)
                }
                HStack {
                    Text("Upload Limit:")
                    TextField("0 = unlimited", value: Binding(
                        get: { coordinator.settings.maxOverallUploadLimit },
                        set: { coordinator.settings.maxOverallUploadLimit = $0 }
                    ), format: .number.grouping(.never))
                    .frame(width: 120)
                    Text("B/s")
                        .foregroundStyle(.secondary)
                }
            }

            Section("Speed Schedule") {
                Toggle("Enable Schedule", isOn: Binding(
                    get: { coordinator.settings.speedScheduleEnabled },
                    set: { coordinator.settings.speedScheduleEnabled = $0 }
                ))

                if coordinator.settings.speedScheduleEnabled {
                    HStack {
                        Picker("Start", selection: Binding(get: { coordinator.settings.speedScheduleStartHour }, set: { coordinator.settings.speedScheduleStartHour = $0 })) {
                            ForEach(0..<24) { Text(String(format: "%02d:00", $0)).tag($0) }
                        }
                        Picker("End", selection: Binding(get: { coordinator.settings.speedScheduleEndHour }, set: { coordinator.settings.speedScheduleEndHour = $0 })) {
                            ForEach(0..<24) { Text(String(format: "%02d:00", $0)).tag($0) }
                        }
                    }
                }
            }

            Section("Proxy") {
                Toggle("Use Proxy", isOn: Binding(
                    get: { coordinator.settings.useProxy },
                    set: { coordinator.settings.useProxy = $0 }
                ))
                if coordinator.settings.useProxy {
                    TextField("Host", text: Binding(
                        get: { coordinator.settings.proxyHost },
                        set: { coordinator.settings.proxyHost = $0 }
                    ))
                    TextField("Port", value: Binding(
                        get: { coordinator.settings.proxyPort },
                        set: { coordinator.settings.proxyPort = $0 }
                    ), format: .number)
                }
            }
        }
        .formStyle(.grouped)
    }
}

// MARK: - Advanced

struct AdvancedPrefs: View {
    @Environment(AppCoordinator.self) private var coordinator

    var body: some View {
        Form {
            Section("RPC") {
                Stepper("Listen Port: \(coordinator.settings.rpcListenPort)", value: Binding(
                    get: { coordinator.settings.rpcListenPort },
                    set: { coordinator.settings.rpcListenPort = $0 }
                ), in: 1024...65535)
            }

            Section("Engine") {
                TextField("Custom aria2c Path", text: Binding(
                    get: { coordinator.settings.aria2BinaryPath ?? "" },
                    set: { coordinator.settings.aria2BinaryPath = $0.isEmpty ? nil : $0 }
                ))
            }
        }
        .formStyle(.grouped)
    }
}
