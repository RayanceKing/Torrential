import SwiftUI
import SwiftData
import TorrentialCore
import TorrentialUI

@main
struct TorrentialMacApp: App {
    @State private var coordinator: AppCoordinator

    init() {
        let container = AppCoordinator.createModelContainer()
        _coordinator = State(initialValue: AppCoordinator(modelContainer: container))
    }

    var body: some Scene {
        WindowGroup {
            MainLayout()
                .environment(coordinator)
        }
        .modelContainer(coordinator.modelContainer)
        .windowStyle(.hiddenTitleBar)
        .windowToolbarStyle(.unified)
        .defaultSize(width: 960, height: 640)

        MenuBarExtra("Torrential", systemImage: "arrow.down.circle.fill") {
            MenuBarView()
                .environment(coordinator)
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        // Graceful shutdown is handled by the coordinator in the scene phase
        return .terminateNow
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Auto-start engine
        Task {
            // Engine starts on first download, not on launch
        }
    }
}
