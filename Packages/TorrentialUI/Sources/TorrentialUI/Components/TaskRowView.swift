import SwiftUI
import TorrentialCore

public struct TaskRowView: View {
    let task: DownloadTask
    let isSelected: Bool

    public init(task: DownloadTask, isSelected: Bool = false) {
        self.task = task
        self.isSelected = isSelected
    }

    public var body: some View {
        VStack(spacing: 6) {
            HStack {
                statusIcon
                    .font(.title3)

                VStack(alignment: .leading, spacing: 2) {
                    Text(task.displayName)
                        .font(.body)
                        .fontWeight(.medium)
                        .lineLimit(1)

                    Text(statusDescription)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text(task.formattedDownloadSpeed)
                        .font(.caption)
                        .monospacedDigit()

                    Text(etaText)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }

            ProgressBarView(progress: task.progress)
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 12)
        .background(rowBackgroundStyle, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(.white.opacity(isSelected ? 0.18 : 0.08), lineWidth: 1)
        }
        .clipShape(.rect(cornerRadius: 12, style: .continuous))
    }

    private var statusIcon: some View {
        Group {
            switch task.status {
            case .active:
                Image(systemName: task.isSeeder ? "arrow.up.circle.fill" : "arrow.down.circle.fill")
                    .foregroundStyle(task.isSeeder ? .blue : .green)
            case .waiting:
                Image(systemName: "clock.fill")
                    .foregroundStyle(.orange)
            case .paused:
                Image(systemName: "pause.circle.fill")
                    .foregroundStyle(.yellow)
            case .error:
                Image(systemName: "exclamationmark.circle.fill")
                    .foregroundStyle(.red)
            case .complete:
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            case .removed:
                Image(systemName: "trash.circle.fill")
                    .foregroundStyle(.secondary)
            case .unknown:
                Image(systemName: "questionmark.circle")
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var rowBackgroundStyle: AnyShapeStyle {
        if isSelected {
            AnyShapeStyle(.selection)
        } else {
            AnyShapeStyle(.thinMaterial)
        }
    }

    private var statusDescription: String {
        let progressStr = String(format: "%.1f%%", task.progress * 100)
        switch task.status {
        case .active:
            if task.isSeeder { return "Seeding — \(progressStr)" }
            return "Downloading — \(progressStr)"
        case .waiting: return "Waiting"
        case .paused: return "Paused — \(progressStr)"
        case .error: return task.errorMessage ?? "Error"
        case .complete: return "Complete — \(task.formattedTotalLength)"
        case .removed: return "Removed"
        case .unknown: return "Unknown"
        }
    }

    private var etaText: String {
        guard task.status == .active, !task.isSeeder, let eta = task.etaSeconds else { return "" }
        if eta < 60 { return "< 1m" }
        if eta < 3600 { return "\(Int(eta / 60))m" }
        return "\(Int(eta / 3600))h \(Int(eta.truncatingRemainder(dividingBy: 3600) / 60))m"
    }
}
