import SwiftUI
import WidgetKit

/// A budget ring for widgets: the used share in the status colour on a
/// track. With Liquid Glass (tinted or clear Home Screen) the system paints
/// everything white, so the track turns translucent to stay visible.
struct WidgetRing<Label: View>: View {
    /// 0…1 (anything over 1 shows a full ring).
    let fraction: Double
    let color: Color
    var lineWidth = 7.0
    @ViewBuilder var label: Label
    @Environment(\.widgetRenderingMode) private var mode

    var body: some View {
        ZStack {
            Circle().stroke(mode == .fullColor ? Theme.well : Color.primary.opacity(0.22), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: min(1, max(0, fraction)))
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .widgetAccentable()
            label
        }
        .padding(lineWidth / 2)
    }
}
