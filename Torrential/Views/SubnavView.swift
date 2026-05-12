import SwiftUI
import TorrentialCore
import TorrentialUI

struct SubnavView: View {
    let nav: NavigationItem
    @Binding var selection: TaskFilter?
    @Environment(AppCoordinator.self) private var coordinator

    var body: some View {
        Group {
            switch nav {
            case .tasks:
                taskFilterList
            case .addTask:
                Text("Add a Download")
                    .font(.headline)
                    .padding()
            case .preferences:
                Text("Preferences")
                    .font(.headline)
                    .padding()
            case .about:
                Text("About")
                    .font(.headline)
                    .padding()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.thinMaterial)
    }

    private var taskFilterList: some View {
        List(selection: $selection) {
            Section {
                ForEach(TaskFilter.allCases) { filter in
                    Label(filter.label, systemImage: filter.iconName)
                        .id(filter)
                }
            }
        }
        .listStyle(.sidebar)
        .scrollContentBackground(.hidden)
    }
}
