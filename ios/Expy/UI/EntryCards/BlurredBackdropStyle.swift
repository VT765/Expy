import SwiftUI

/// A full-screen blurred, dimmed backdrop that acts as a "close" button.
struct BlurredBackdropStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        Rectangle()
            .fill(.ultraThinMaterial)
            .overlay(Theme.scrim.opacity(0.35))
            // The button's own title ("Close") stays its accessibility label.
            .overlay { configuration.label.opacity(0) }
    }
}
