import SwiftUI
import WidgetKit

/// A horizontal progress bar for widgets, with an optional tick marking where
/// things should be (for example, today's share of the budget).
struct WidgetBar: View {
    /// 0…1.
    let fraction: Double
    let color: Color
    /// 0…1; where the tick sits.
    var marker: Double?
    var height = 10.0
    @Environment(\.widgetRenderingMode) private var mode

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            ZStack(alignment: .leading) {
                // The bar keeps its own height; extra room is only for the marker's overhang.
                Capsule().fill(mode == .fullColor ? Theme.raised : Color.primary.opacity(0.22))
                    .frame(height: height)
                Capsule().fill(color)
                    .frame(width: max(height, w * min(1, max(0, fraction))), height: height)
                    .widgetAccentable()
                if let marker {
                    Capsule().fill(Theme.ink)
                        .frame(width: 2.5, height: height + 8)
                        .offset(x: min(w - 2.5, max(0, w * min(1, marker) - 1.25)))
                }
            }
            .frame(height: geo.size.height)
        }
        .frame(height: marker == nil ? height : height + 8)
        .accessibilityHidden(true)
    }
}
