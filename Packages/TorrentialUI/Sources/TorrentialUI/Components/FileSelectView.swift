import SwiftUI
import TorrentialCore

public struct FileSelectView: View {
    let files: [TaskFile]
    let onToggle: ((Int) -> Void)?

    public init(files: [TaskFile], onToggle: ((Int) -> Void)? = nil) {
        self.files = files
        self.onToggle = onToggle
    }

    public var body: some View {
        List(files, id: \.index) { file in
            HStack {
                Toggle(isOn: Binding(
                    get: { file.selected },
                    set: { _ in onToggle?(file.index) }
                )) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(file.fileName)
                            .font(.body)
                            .lineLimit(1)
                        Text(file.formattedLength)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Spacer()

                if file.length > 0 {
                    Text(String(format: "%.1f%%", file.progress * 100))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }
            }
            .padding(.vertical, 2)
        }
        .listStyle(.plain)
    }
}
