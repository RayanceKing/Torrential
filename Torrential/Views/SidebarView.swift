import SwiftUI
import TorrentialCore
import TorrentialUI

struct SidebarView: View {
    @Binding var selection: NavigationItem
    @Environment(AppCoordinator.self) private var coordinator

    var body: some View {
        List(selection: $selection) {
            Section {
                ForEach(NavigationItem.allCases) { item in
                    Label(item.label, systemImage: item.iconName)
                        .id(item)
                }
            }

            Section {
                VStack(spacing: 4) {
                    Text("Download")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    SpeedometerView(
                        downloadSpeed: coordinator.globalStat.downloadSpeedInt,
                        uploadSpeed: coordinator.globalStat.uploadSpeedInt
                    )
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 4)
            }
        }
        .listStyle(.sidebar)
        .scrollContentBackground(.hidden)
        .background(.thinMaterial)
    }
}
