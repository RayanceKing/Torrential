import SwiftUI

public struct GlassButton<Label: View>: View {
    let action: () -> Void
    let label: () -> Label
    let isPressed: Bool

    @State private var hovering = false

    public init(
        isPressed: Bool = false,
        action: @escaping () -> Void,
        @ViewBuilder label: @escaping () -> Label
    ) {
        self.isPressed = isPressed
        self.action = action
        self.label = label
    }

    public var body: some View {
        Button(action: action) {
            label()
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .glass(hovering ? 0.6 : 0.3, cornerRadius: 8)
                .scaleEffect(isPressed ? 0.97 : 1.0)
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
        .animation(.easeInOut(duration: 0.15), value: hovering)
        .animation(.easeInOut(duration: 0.1), value: isPressed)
    }
}

public struct GlassIconButton: View {
    let systemName: String
    let action: () -> Void

    public init(systemName: String, action: @escaping () -> Void) {
        self.systemName = systemName
        self.action = action
    }

    public var body: some View {
        GlassButton(action: action) {
            Image(systemName: systemName)
                .font(.body)
        }
    }
}
