import SwiftUI

/// Day header with its total inline ("MON 24 · ₹1,240"), or category header
/// with count, total and share bar.
struct HistorySectionHeader: View {
    let title: String
    let count: Int
    let total: Double
    let share: Double
    let colorHex: String?
    let byCategory: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                if byCategory {
                    Text(title).font(.app(13, .semibold)).foregroundStyle(Theme.ink)
                    Text("· \(count)").font(.app(13)).foregroundStyle(Theme.faint)
                    Spacer()
                    Text(Fmt.flow(spending: total)).font(.app(13, .semibold))
                        .foregroundStyle(total < -0.004 ? Theme.positive : Theme.ink)
                } else {
                    // The day's total right after its name; green "+" when more came in.
                    (Text(title.uppercased()).foregroundStyle(Theme.faint)
                     + Text("  ·  ").foregroundStyle(Theme.faint)
                     + Text(Fmt.flow(spending: total)).foregroundStyle(total < -0.004 ? Theme.positive : Theme.sub))
                        .tracking(0.8)
                        .font(.app(12, .medium))
                        .monospacedDigit()
                    Spacer()
                }
            }
            if byCategory, share > 0 {
                FractionBar(fraction: share, color: Theme.category(colorHex ?? "#9DB0C4"), height: 4)
            }
        }
        // Day headers stay pinned, so they're kept to a slim bar.
        .padding(.top, byCategory ? 10 : 0)
        .listRowInsets(EdgeInsets(top: byCategory ? 8 : 6, leading: Theme.gutter, bottom: byCategory ? 8 : 6, trailing: Theme.gutter))
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}
