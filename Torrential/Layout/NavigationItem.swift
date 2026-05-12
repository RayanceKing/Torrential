import Foundation

enum NavigationItem: String, CaseIterable, Identifiable {
    case tasks
    case addTask
    case preferences
    case about

    var id: String { rawValue }

    var label: String {
        switch self {
        case .tasks: return "Tasks"
        case .addTask: return "Add Task"
        case .preferences: return "Preferences"
        case .about: return "About"
        }
    }

    var iconName: String {
        switch self {
        case .tasks: return "arrow.down.doc"
        case .addTask: return "plus.circle"
        case .preferences: return "gearshape"
        case .about: return "info.circle"
        }
    }
}

enum TaskFilter: String, CaseIterable, Identifiable {
    case all
    case active
    case waiting
    case paused
    case completed
    case stopped

    var id: String { rawValue }

    var label: String {
        switch self {
        case .all: return "All"
        case .active: return "Active"
        case .waiting: return "Waiting"
        case .paused: return "Paused"
        case .completed: return "Completed"
        case .stopped: return "Stopped"
        }
    }

    var iconName: String {
        switch self {
        case .all: return "tray.full"
        case .active: return "arrow.down.circle"
        case .waiting: return "clock"
        case .paused: return "pause.circle"
        case .completed: return "checkmark.circle"
        case .stopped: return "stop.circle"
        }
    }
}
