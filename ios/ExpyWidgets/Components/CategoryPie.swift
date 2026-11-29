import Charts
import SwiftUI
import WidgetKit

/// A donut of this cycle's spending by category, with an optional label in
/// the middle. An empty ring when nothing's been spent yet. VoiceOver reads
/// the breakdown from the widget (see `WidgetSnapshot.pieDescription`).
struct CategoryPie<Center: View>: View {
    let slices: [WidgetCategory]
    var innerRatio = 0.6
    @ViewBuilder var center: Center
    @Environment(\.widgetRenderingMode) private var mode

    var body: some View {
        ZStack {
            if slices.contains(where: { ($0.amount ?? 0) > 0 }) {
                Chart(Array(slices.enumerated()), id: \.element.id) { i, s in
                    SectorMark(angle: .value("Spent", s.amount ?? 0), innerRadius: .ratio(innerRatio), angularInset: 1.5)
                        .cornerRadius(3)
                        .foregroundStyle(s.sliceColor(index: i, mode: mode))
                }
                .chartLegend(.hidden)
                .widgetAccentable()
            } else {
                Circle().strokeBorder(mode == .fullColor ? Theme.well : Color.primary.opacity(0.22), lineWidth: 6)
            }
            center
        }
        .accessibilityHidden(true)
    }
}
