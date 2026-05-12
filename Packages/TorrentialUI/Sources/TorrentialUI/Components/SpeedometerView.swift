import SwiftUI
import TorrentialCore

public struct SpeedometerView: View {
    let downloadSpeed: Int64
    let uploadSpeed: Int64

    public init(downloadSpeed: Int64, uploadSpeed: Int64) {
        self.downloadSpeed = downloadSpeed
        self.uploadSpeed = uploadSpeed
    }

    public var body: some View {
        HStack(spacing: 12) {
            HStack(spacing: 4) {
                Image(systemName: "arrow.down")
                    .font(.caption)
                    .foregroundStyle(.green)
                Text(formatSpeed(downloadSpeed))
                    .font(.caption)
                    .fontWeight(.medium)
                    .monospacedDigit()
            }

            Divider()
                .frame(height: 12)

            HStack(spacing: 4) {
                Image(systemName: "arrow.up")
                    .font(.caption)
                    .foregroundStyle(.blue)
                Text(formatSpeed(uploadSpeed))
                    .font(.caption)
                    .fontWeight(.medium)
                    .monospacedDigit()
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .glass(0.4, cornerRadius: 8)
    }

    private func formatSpeed(_ bytes: Int64) -> String {
        let formatter = ByteCountFormatter()
        formatter.countStyle = .file
        return formatter.string(fromByteCount: bytes) + "/s"
    }
}

public struct SpeedometerBar: View {
    let downloadSpeed: Int64
    let uploadSpeed: Int64

    public init(downloadSpeed: Int64 = 0, uploadSpeed: Int64 = 0) {
        self.downloadSpeed = downloadSpeed
        self.uploadSpeed = uploadSpeed
    }

    public var body: some View {
        HStack {
            Spacer()
            SpeedometerView(downloadSpeed: downloadSpeed, uploadSpeed: uploadSpeed)
            Spacer()
        }
        .padding(.vertical, 6)
        .glass(0.3, cornerRadius: 0)
    }
}
