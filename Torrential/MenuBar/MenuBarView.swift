import SwiftUI
import TorrentialCore

struct MenuBarView: View {
    @Environment(AppCoordinator.self) private var coordinator

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Torrential")
                .font(.headline)
                .padding(.horizontal, 12)
                .padding(.top, 8)

            SpeedLabel(
                icon: "arrow.down",
                label: "Download",
                speed: coordinator.globalStat.downloadSpeedInt
            )
            SpeedLabel(
                icon: "arrow.up",
                label: "Upload",
                speed: coordinator.globalStat.uploadSpeedInt
            )

            Divider()

            Group {
                Text("Active: \(coordinator.globalStat.activeCount)")
                Text("Waiting: \(coordinator.globalStat.waitingCount)")
                Text("Stopped: \(coordinator.globalStat.stoppedCount)")
            }
            .font(.caption)
            .padding(.horizontal, 12)

            Divider()

            if coordinator.engineState == .running {
                Button("Pause All") {
                    Task { try? await coordinator.pauseAll() }
                }
                .keyboardShortcut("p", modifiers: [.command, .shift])
            } else {
                Button("Start Engine") {
                    Task { try? await coordinator.startEngine() }
                }
            }

            Divider()

            Button("Open Torrential") {
                NSApp.activate(ignoringOtherApps: true)
            }
            .keyboardShortcut("o", modifiers: [.command])

            Button("Quit Torrential") {
                Task { await coordinator.shutdown() }
                NSApp.terminate(nil)
            }
            .keyboardShortcut("q", modifiers: [.command])
        }
        .frame(minWidth: 200)
    }
}

struct SpeedLabel: View {
    let icon: String
    let label: String
    let speed: Int64

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption)
            Text("\(label):")
                .font(.caption)
            Text(formatSpeed(speed))
                .font(.caption)
                .monospacedDigit()
                .fontWeight(.medium)
        }
        .padding(.horizontal, 12)
    }

    private func formatSpeed(_ bytes: Int64) -> String {
        let formatter = ByteCountFormatter()
        formatter.countStyle = .file
        return formatter.string(fromByteCount: bytes) + "/s"
    }
}
