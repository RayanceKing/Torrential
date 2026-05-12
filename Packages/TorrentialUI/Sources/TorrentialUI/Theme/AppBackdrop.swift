import SwiftUI

public struct AppBackdrop: View {
    @Environment(\.colorScheme) private var colorScheme

    public init() {}

    public var body: some View {
        ZStack {
            LinearGradient(
                colors: baseColors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            RadialGradient(
                colors: [
                    AppTheme.shared.backgroundAccentColor.opacity(colorScheme == .dark ? 0.34 : 0.20),
                    .clear,
                ],
                center: .topTrailing,
                startRadius: 40,
                endRadius: 520
            )

            RadialGradient(
                colors: [
                    AppTheme.shared.downloadColor.opacity(colorScheme == .dark ? 0.16 : 0.10),
                    .clear,
                ],
                center: .bottomLeading,
                startRadius: 60,
                endRadius: 460
            )
        }
    }

    private var baseColors: [Color] {
        if colorScheme == .dark {
            [
                AppTheme.shared.backgroundTopColor,
                AppTheme.shared.backgroundBottomColor,
            ]
        } else {
            [
                Color(red: 0.92, green: 0.96, blue: 1.00),
                Color(red: 0.82, green: 0.90, blue: 0.97),
            ]
        }
    }
}

public struct AppSurfaceModifier: ViewModifier {
    let cornerRadius: CGFloat
    let material: Material

    public init(cornerRadius: CGFloat = 16, material: Material = .thinMaterial) {
        self.cornerRadius = cornerRadius
        self.material = material
    }

    public func body(content: Content) -> some View {
        content
            .background(material, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(AppTheme.shared.surfaceStrokeColor, lineWidth: 1)
            }
    }
}

extension View {
    public func appSurface(cornerRadius: CGFloat = 16, material: Material = .thinMaterial) -> some View {
        modifier(AppSurfaceModifier(cornerRadius: cornerRadius, material: material))
    }
}
