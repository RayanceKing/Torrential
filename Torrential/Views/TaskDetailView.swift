import SwiftUI
import TorrentialCore
import TorrentialUI

struct TaskDetailView: View {
    let task: DownloadTask
    @Environment(AppCoordinator.self) private var coordinator
    @State private var selectedTab: DetailTab = .files

    enum DetailTab: String, CaseIterable {
        case files
        case peers
        case trackers
        case info

        var label: String { rawValue.capitalized }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            headerSection
                .padding()
                .appSurface(cornerRadius: 18, material: .regularMaterial)
                .padding()

            // Tabs
            Picker("Detail", selection: $selectedTab) {
                ForEach(DetailTab.allCases, id: \.self) { tab in
                    Text(tab.label).tag(tab)
                }
            }
            .pickerStyle(.segmented)
            .padding()

            // Content
            tabContent
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Action bar
            actionBar
                .padding()
                .appSurface(cornerRadius: 18, material: .regularMaterial)
                .padding()
        }
        .background(AppBackdrop().opacity(0.55))
        .navigationTitle(task.displayName)
    }

    private var headerSection: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(task.displayName)
                        .font(.title2)
                        .fontWeight(.bold)
                        .lineLimit(2)

                    HStack(spacing: 8) {
                        statusBadge
                        Text(String(format: "%.1f%%", task.progress * 100))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
            }

            GlassProgressBarView(progress: task.progress, height: 8)

            HStack(spacing: 24) {
                infoItem(label: "Download", value: task.formattedDownloadSpeed)
                infoItem(label: "Upload", value: task.formattedUploadSpeed)
                infoItem(label: "ETA", value: formatETA())
                infoItem(label: "Size", value: task.formattedTotalLength)
                infoItem(label: "Seeds", value: "\(task.numSeeders)")
                infoItem(label: "Connections", value: "\(task.connections)")
            }
        }
    }

    private var statusBadge: some View {
        Text(task.status.rawValue.capitalized)
            .font(.caption)
            .fontWeight(.medium)
            .padding(.horizontal, 8)
            .padding(.vertical, 2)
            .background(statusColor.opacity(0.2))
            .foregroundStyle(statusColor)
            .clipShape(Capsule())
    }

    private var statusColor: Color {
        switch task.status {
        case .active: return task.isSeeder ? .blue : .green
        case .waiting: return .orange
        case .paused: return .yellow
        case .error: return .red
        case .complete: return .green
        case .removed, .unknown: return .secondary
        }
    }

    @ViewBuilder
    private var tabContent: some View {
        switch selectedTab {
        case .files:
            FileSelectView(files: task.files)
        case .peers:
            Text("Peer information will appear here during active downloads")
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .trackers:
            TrackerListView(trackers: task.trackers)
        case .info:
            infoContent
        }
    }

    private var infoContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                infoRow("GID", task.gid)
                if let hash = task.infoHash {
                    infoRow("Info Hash", hash)
                }
                infoRow("Directory", task.dir)
                infoRow("Total Size", task.formattedTotalLength)
                infoRow("Downloaded", ByteCountFormatter.string(fromByteCount: task.completedLength, countStyle: .file))
                infoRow("Uploaded", ByteCountFormatter.string(fromByteCount: task.uploadLength, countStyle: .file))
                infoRow("Connections", "\(task.connections)")
                infoRow("Seeds", "\(task.numSeeders)")
                infoRow("Added", task.addedAt.formatted())
                if let completed = task.completedAt {
                    infoRow("Completed", completed.formatted())
                }
                if let err = task.errorMessage {
                    infoRow("Error", err)
                }
            }
            .padding()
        }
    }

    private var actionBar: some View {
        HStack(spacing: 12) {
            if task.status == .active || task.status == .waiting {
                Button(action: { Task { try? await coordinator.pauseTask(task.gid) } }) {
                    Label("Pause", systemImage: "pause.fill")
                }
            }
            if task.status == .paused {
                Button(action: { Task { try? await coordinator.resumeTask(task.gid) } }) {
                    Label("Resume", systemImage: "play.fill")
                }
            }

            Spacer()

            Button(role: .destructive, action: {
                Task { try? await coordinator.removeTask(task.gid) }
            }) {
                Label("Remove", systemImage: "trash")
            }
        }
    }

    private func infoItem(label: String, value: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.caption)
                .fontWeight(.semibold)
                .monospacedDigit()
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }

    private func infoRow(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.body)
                .textSelection(.enabled)
        }
    }

    private func formatETA() -> String {
        guard let eta = task.etaSeconds else { return "--" }
        if eta < 60 { return "< 1m" }
        if eta < 3600 { return "\(Int(eta / 60))m" }
        return "\(Int(eta / 3600))h \(Int(eta.truncatingRemainder(dividingBy: 3600) / 60))m"
    }
}

struct TrackerListView: View {
    let trackers: [Tracker]

    var body: some View {
        if trackers.isEmpty {
            Text("No tracker information available")
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            List(trackers) { tracker in
                VStack(alignment: .leading, spacing: 4) {
                    Text(tracker.url)
                        .font(.caption)
                        .lineLimit(2)
                    if let status = tracker.status {
                        Text(status)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 2)
            }
        }
    }
}
