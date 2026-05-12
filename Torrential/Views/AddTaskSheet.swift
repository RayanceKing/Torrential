import SwiftUI
import TorrentialCore
import TorrentialUI
internal import UniformTypeIdentifiers

struct AddTaskSheet: View {
    @Binding var isPresented: Bool
    @Environment(AppCoordinator.self) private var coordinator

    @State private var uri: String = ""
    @State private var showAdvanced: Bool = false
    @State private var downloadDir: String = DownloadTask.defaultDownloadDir
    @State private var isAdding: Bool = false
    @State private var errorMessage: String?

    var body: some View {
        VStack(spacing: 0) {
            // Title bar
            HStack {
                Text("Add Download")
                    .font(.headline)
                Spacer()
                Button("Cancel") { isPresented = false }
                    .keyboardShortcut(.escape, modifiers: [])
            }
            .padding()

            Divider()

            VStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("URL or Magnet Link")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    TextField("https://example.com/file.zip or magnet:?xt=urn:btih:...", text: $uri)
                        .textFieldStyle(.roundedBorder)
                        .font(.body)
                }

                HStack {
                    Button("Choose .torrent File...") {
                        pickTorrentFile()
                    }
                    Spacer()
                }

                if showAdvanced {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Download Directory")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        HStack {
                            TextField("", text: $downloadDir)
                                .textFieldStyle(.roundedBorder)
                            Button("Choose...") {
                                pickDirectory()
                            }
                        }
                    }
                }

                HStack {
                    Button(action: { showAdvanced.toggle() }) {
                        Label(showAdvanced ? "Hide Options" : "Show Options", systemImage: "ellipsis.circle")
                    }
                    .buttonStyle(.link)

                    Spacer()

                    Button("Add") {
                        addTask()
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(uri.trimmingCharacters(in: .whitespaces).isEmpty || isAdding)
                    .keyboardShortcut(.return, modifiers: [])
                }

                if let error = errorMessage {
                    Text(error)
                        .foregroundStyle(.red)
                        .font(.caption)
                }

                if isAdding {
                    ProgressView()
                        .controlSize(.small)
                }
            }
            .padding(24)
        }
        .frame(width: 520)
    }

    private func addTask() {
        let trimmed = uri.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }

        isAdding = true
        errorMessage = nil
        Task {
            do {
                _ = try await coordinator.addDownload(uri: trimmed)
                isPresented = false
            } catch {
                errorMessage = error.localizedDescription
                isAdding = false
            }
        }
    }

    private func pickTorrentFile() {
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
                isPresented = false
            } catch {
                errorMessage = error.localizedDescription
                isAdding = false
            }
        }
    }

    private func pickDirectory() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        guard panel.runModal() == .OK, let url = panel.url else { return }
        downloadDir = url.path
    }
}
