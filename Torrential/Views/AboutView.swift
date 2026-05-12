import SwiftUI
import TorrentialUI

struct AboutView: View {
    var body: some View {
        VStack(spacing: 24) {
            Image(nsImage: NSImage(named: "AppIcon") ?? NSImage())
                .resizable()
                .frame(width: 80, height: 80)

            VStack(spacing: 4) {
                Text("Torrential")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                Text("Pure Swift BitTorrent Download Manager")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            VStack(spacing: 4) {
                Text("Version 0.1.0")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("Powered by aria2")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding(40)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppBackdrop().opacity(0.55))
    }
}
