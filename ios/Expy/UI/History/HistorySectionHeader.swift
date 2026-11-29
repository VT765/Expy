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
                        .tracking(1)
                        .font(.app(13))
                        .monospacedDigit()
                    Spacer()
                }
            }
            if byCategory, share > 0 {
                FractionBar(fraction: share, color: Theme.category(colorHex ?? "#9DB0C4"), height: 4)
            }
        }
        .padding(.top, 10)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}
