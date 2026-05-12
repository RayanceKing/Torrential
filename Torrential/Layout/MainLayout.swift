import SwiftUI
import TorrentialCore
import TorrentialUI

struct MainLayout: View {
    @Environment(AppCoordinator.self) private var coordinator
    @State private var selectedNav: NavigationItem = .tasks
    @State private var selectedFilter: TaskFilter? = .all
    @State private var selectedTask: DownloadTask?
    @State private var showAddSheet = false

    var body: some View {
        NavigationSplitView {
            SidebarView(selection: $selectedNav)
                .navigationSplitViewColumnWidth(min: 180, ideal: 220, max: 280)
        } content: {
            SubnavView(nav: selectedNav, selection: $selectedFilter)
                .navigationSplitViewColumnWidth(min: 160, ideal: 200, max: 260)
        } detail: {
            DetailView(
                nav: selectedNav,
                filter: $selectedFilter,
                selectedTask: $selectedTask,
                showAddSheet: $showAddSheet
            )
        }
        .background {
            AppBackdrop()
                .ignoresSafeArea()
        }
        .tint(AppTheme.shared.accentColor)
        .safeAreaInset(edge: .bottom) {
            SpeedometerBar(
                downloadSpeed: coordinator.globalStat.downloadSpeedInt,
                uploadSpeed: coordinator.globalStat.uploadSpeedInt
            )
        }
        .toolbar {
            ToolbarItemGroup {
                if coordinator.engineState == .running {
                    Button(action: { Task { try? await coordinator.pauseAll() } }) {
                        Label("Pause All", systemImage: "pause.fill")
                    }
                }

                Button(action: { showAddSheet = true }) {
                    Label("Add", systemImage: "plus")
                }

                if coordinator.engineState != .running {
                    Button(action: { Task { try? await coordinator.startEngine() } }) {
                        Label("Start Engine", systemImage: "play.fill")
                    }
                }
            }
        }
        .sheet(isPresented: $showAddSheet) {
            AddTaskSheet(isPresented: $showAddSheet)
                .environment(coordinator)
        }
        .onAppear {
            Task {
                if coordinator.engineState == .stopped {
                    try? await coordinator.startEngine()
                }
            }
        }
    }
}
