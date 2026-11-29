import SwiftUI
import WidgetKit

/// A block inside a widget whose corners sit concentric with the widget's own
/// (`ContainerRelativeShape`), for grouping a few small rows.
struct WidgetTile<Content: View>: View {
    var padding = 8.0
    @ViewBuilder var content: Content
    @Environment(\.widgetRenderingMode) private var mode

    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(ContainerRelativeShape().fill(mode == .fullColor ? Theme.card.opacity(0.72) : Color.primary.opacity(0.12)))
    }
}
