import SwiftUI
import SwiftData
import TorrentialCore
import TorrentialUI
internal import UniformTypeIdentifiers

struct DetailView: View {
    let nav: NavigationItem
    @Binding var filter: TaskFilter?
    @Binding var selectedTask: DownloadTask?
    @Binding var showAddSheet: Bool
    @Environment(AppCoordinator.self) private var coordinator

    var body: some View {
        Group {
            switch nav {
            case .tasks:
                if let task = selectedTask {
                    TaskDetailView(task: task)
                } else {
                    TaskListView(filter: filter ?? .all, selection: $selectedTask)
                }
            case .addTask:
                AddTaskView()
            case .preferences:
                PreferencesView()
            case .about:
                AboutView()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppBackdrop().opacity(0.55))
    }
}

struct AddTaskView: View {
    @Environment(AppCoordinator.self) private var coordinator

    @State private var uri: String = ""
    @State private var isAdding: Bool = false
    @State private var errorMessage: String?

    var body: some View {
        VStack(spacing: 20) {
            Text("Add Download")
                .font(.title)
                .fontWeight(.semibold)

            VStack(spacing: 12) {
                TextField("Paste URL, magnet link, or torrent file path", text: $uri)
                    .textFieldStyle(.roundedBorder)
                    .frame(maxWidth: 500)

                HStack {
                    Button("Add URL") {
                        addURI()
                    }
                    .disabled(uri.trimmingCharacters(in: .whitespaces).isEmpty || isAdding)
                    .keyboardShortcut(.return, modifiers: [])

                    Button("Choose Torrent File...") {
                        chooseTorrentFile()
                    }
                }
            }

            if let error = errorMessage {
                Text(error)
                    .foregroundStyle(.red)
                    .font(.caption)
            }

            if isAdding {
                ProgressView()
            }

            Spacer()
        }
        .padding(40)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppBackdrop().opacity(0.55))
    }

    private func addURI() {
        let trimmed = uri.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }

        isAdding = true
        errorMessage = nil
        Task {
            do {
                _ = try await coordinator.addDownload(uri: trimmed)
                uri = ""
                isAdding = false
            } catch {
                errorMessage = error.localizedDescription
                isAdding = false
            }
        }
    }

    private func chooseTorrentFile() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.init(filenameExtension: "torrent") ?? .data]
        panel.allowsMultipleSelection = false

        guard panel.runModal() == .OK, let url = panel.url else { return }

        isAdding = true
        errorMessage = nil
        Task {
            do {
                let data = try Data(contentsOf: url)
                _ = try await coordinator.addTorrentFile(data: data)
                isAdding = false
            } catch {
                errorMessage = error.localizedDescription
                isAdding = false
            }
        }
    }
}
