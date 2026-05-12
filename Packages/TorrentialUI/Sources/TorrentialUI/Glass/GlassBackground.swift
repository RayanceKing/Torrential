import SwiftUI

public struct GlassBackground<Content: View>: View {
    let intensity: CGFloat
    let cornerRadius: CGFloat
    let padding: CGFloat
    @ViewBuilder let content: () -> Content

    public init(
        intensity: CGFloat = 0.5,
        cornerRadius: CGFloat = 12,
        padding: CGFloat = 16,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.intensity = intensity
        self.cornerRadius = cornerRadius
        self.padding = padding
        self.content = content
    }

    public var body: some View {
        content()
            .padding(padding)
            .glass(intensity, cornerRadius: cornerRadius)
    }
}

public struct GlassCard<Content: View>: View {
    @ViewBuilder let content: () -> Content

    public init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }

    public var body: some View {
        GlassBackground(intensity: 0.4, cornerRadius: 16) {
            content()
        }
    }
}
