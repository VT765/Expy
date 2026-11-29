import SwiftUI
import WidgetKit

/// Emoji, name and amount, over a thin bar in the category's colour.
struct TopCategoryRow: View {
    let category: WidgetCategory
    /// What the bar is a share of (this cycle's spending).
    let cycleTotal: Double
    @Environment(\.widgetRenderingMode) private var mode

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 8) {
                if mode == .fullColor { Text(category.emoji).font(.system(size: 15)) }
                Text(category.name).font(.app(14, .semibold)).foregroundStyle(Theme.ink).lineLimit(1)
                Spacer()
                Text(Fmt.money(category.amount ?? 0)).font(.app(14, .semibold)).monospacedDigit().foregroundStyle(Theme.ink)
            }
            WidgetBar(fraction: cycleTotal > 0 ? (category.amount ?? 0) / cycleTotal : 0,
                      color: Theme.category(category.colorHex), height: 4)
        }
        .accessibilityElement(children: .combine)
    }
}
