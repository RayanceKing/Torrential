import SwiftUI

public struct ProgressBarView: View {
    let progress: Double
    let height: CGFloat

    public init(progress: Double, height: CGFloat = 6) {
        self.progress = max(0, min(progress, 1.0))
        self.height = height
    }

    public var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: height / 2)
                    .fill(.quaternary)

                RoundedRectangle(cornerRadius: height / 2)
                    .fill(.tint)
                    .frame(width: geometry.size.width * progress)
            }
        }
        .frame(height: height)
    }
}

public struct GlassProgressBarView: View {
    let progress: Double
    let height: CGFloat

    public init(progress: Double, height: CGFloat = 6) {
        self.progress = max(0, min(progress, 1.0))
        self.height = height
    }

    public var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: height / 2)
                    .fill(.quaternary)

                if #available(macOS 26.0, iOS 26.0, visionOS 3.0, *) {
                    RoundedRectangle(cornerRadius: height / 2)
                        .glassEffect(in: RoundedRectangle(cornerRadius: height / 2))
                        .frame(width: max(geometry.size.width * progress, height))
                } else {
                    RoundedRectangle(cornerRadius: height / 2)
                        .fill(.tint)
                        .frame(width: geometry.size.width * progress)
                }
            }
        }
        .frame(height: height)
    }
}
