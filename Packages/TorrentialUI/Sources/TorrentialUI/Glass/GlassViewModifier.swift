import SwiftUI

public struct GlassViewModifier: ViewModifier {
    let intensity: CGFloat
    let cornerRadius: CGFloat

    public init(intensity: CGFloat = 0.5, cornerRadius: CGFloat = 12) {
        self.intensity = max(0, min(intensity, 1))
        self.cornerRadius = cornerRadius
    }

    public func body(content: Content) -> some View {
        if #available(macOS 26.0, iOS 26.0, visionOS 3.0, *) {
            content
                .background {
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .glassEffect(in: RoundedRectangle(cornerRadius: cornerRadius))
                }
        } else {
            content
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: cornerRadius))
        }
    }
}

public struct GlassOverlayModifier: ViewModifier {
    let intensity: CGFloat
    let cornerRadius: CGFloat

    public init(intensity: CGFloat = 0.5, cornerRadius: CGFloat = 12) {
        self.intensity = max(0, min(intensity, 1))
        self.cornerRadius = cornerRadius
    }

    public func body(content: Content) -> some View {
        if #available(macOS 26.0, iOS 26.0, visionOS 3.0, *) {
            content
                .overlay {
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .glassEffect(in: RoundedRectangle(cornerRadius: cornerRadius))
                }
        } else {
            content
                .overlay(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: cornerRadius))
        }
    }
}

extension View {
    public func glass(_ intensity: CGFloat = 0.5, cornerRadius: CGFloat = 12) -> some View {
        modifier(GlassViewModifier(intensity: intensity, cornerRadius: cornerRadius))
    }

    public func glassOverlay(_ intensity: CGFloat = 0.5, cornerRadius: CGFloat = 12) -> some View {
        modifier(GlassOverlayModifier(intensity: intensity, cornerRadius: cornerRadius))
    }
}
