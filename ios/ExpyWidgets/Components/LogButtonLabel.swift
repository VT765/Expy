import SwiftUI
import WidgetKit

/// The round "+" that opens Tap. Solid accent in full colour; an outlined
/// circle under Liquid Glass, where a filled one would turn into a white blob.
struct LogButtonLabel: View {
    var size = 32.0
    @Environment(\.widgetRenderingMode) private var mode

    var body: some View {
        Image(systemName: "plus")
            .font(.app(size * 0.47, .bold))
            .foregroundStyle(mode == .fullColor ? Theme.onAccent : Color.primary)
            .frame(width: size, height: size)
            .background {
                if mode == .fullColor {
                    Circle().fill(Theme.accent)
                } else {
                    Circle().strokeBorder(Color.primary.opacity(0.6), lineWidth: 1.5)
                }
            }
            .widgetAccentable()
            .accessibilityLabel("Log an expense")
    }
}
