import SwiftUI

public struct AppTheme: Sendable {
    public static let shared = AppTheme()

    public var accentColor: Color { .blue }
    public var successColor: Color { .green }
    public var warningColor: Color { .orange }
    public var errorColor: Color { .red }
    public var downloadColor: Color { .green }
    public var uploadColor: Color { .blue }
    public var backgroundTopColor: Color { Color(red: 0.07, green: 0.10, blue: 0.16) }
    public var backgroundBottomColor: Color { Color(red: 0.03, green: 0.05, blue: 0.09) }
    public var backgroundAccentColor: Color { Color(red: 0.10, green: 0.48, blue: 0.75) }
    public var surfaceStrokeColor: Color { .white.opacity(0.12) }

    public var sidebarWidth: CGFloat { 220 }
    public var subnavWidth: CGFloat { 200 }

    public var defaultWindowWidth: CGFloat { 960 }
    public var defaultWindowHeight: CGFloat { 640 }
    public var minimumWindowWidth: CGFloat { 800 }
    public var minimumWindowHeight: CGFloat { 500 }
}
