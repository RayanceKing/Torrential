import SwiftUI
import SwiftData
import TorrentialCore
import TorrentialUI

struct TaskListView: View {
    let filter: TaskFilter
    @Binding var selection: DownloadTask?
    @Environment(AppCoordinator.self) private var coordinator

    @Query(sort: \DownloadTask.addedAt, order: .reverse) private var allTasks: [DownloadTask]

    private var filteredTasks: [DownloadTask] {
        switch filter {
        case .all: return allTasks
        case .active: return allTasks.filter { $0.status == .active }
        case .waiting: return allTasks.filter { $0.status == .waiting }
        case .paused: return allTasks.filter { $0.status == .paused }
        case .completed: return allTasks.filter { $0.status == .complete }
        case .stopped: return allTasks.filter { $0.status == .error || $0.status == .removed }
        }
    }

    var body: some View {
        Group {
            if filteredTasks.isEmpty {
                emptyState
            } else {
                List(filteredTasks, selection: $selection) { task in
                    TaskRowView(task: task, isSelected: selection?.gid == task.gid)
                        .contextMenu { taskContextMenu(task) }
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                }
                .listStyle(.inset)
                .scrollContentBackground(.hidden)
            }
        }
        .background(AppBackdrop().opacity(0.55))
        .navigationTitle(filter.label)
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "tray")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text("No Downloads")
                .font(.title2)
                .foregroundStyle(.secondary)
            Text("Add a URL or torrent file to start downloading")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(32)
        .background(AppBackdrop().opacity(0.55))
    }

    @ViewBuilder
    private func taskContextMenu(_ task: DownloadTask) -> some View {
        if task.status == .active || task.status == .waiting {
            Button("Pause") {
                Task { try? await coordinator.pauseTask(task.gid) }
            }
        }
        if task.status == .paused {
            Button("Resume") {
                Task { try? await coordinator.resumeTask(task.gid) }
            }
        }
        Divider()
        Button("Show in Finder") {
            let dir = task.dir.isEmpty ? DownloadTask.defaultDownloadDir : task.dir
            NSWorkspace.shared.selectFile(nil, inFileViewerRootedAtPath: dir)
        }
        if let hash = task.infoHash {
            Button("Copy Magnet Link") {
                let magnet = "magnet:?xt=urn:btih:\(hash)"
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(magnet, forType: .string)
            }
        }
        Divider()
        Button("Remove", role: .destructive) {
            Task { try? await coordinator.removeTask(task.gid) }
        }
        Button("Remove and Delete Files", role: .destructive) {
            Task { try? await coordinator.removeTask(task.gid, deleteData: true) }
        }
    }
}
