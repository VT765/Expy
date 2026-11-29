import SwiftUI

/// Emoji, name, amount; a bar scaled to the top category; share and the
/// change since the previous period.
struct CategoryBreakdownRow: View {
    let total: CategoryTotal
    let category: ExpenseCategory?
    /// Bar length relative to the biggest category, so the top one fills the row.
    let barFraction: Double
    /// Spend in the previous period, if any.
    let previous: Double?
    var shareOf = "spending"
    /// Opens this category's entries in History; nil leaves the row static.
    var open: (() -> Void)?

    var body: some View {
        if let open {
            Button(action: { Haptics.selection(); open() }) { row.contentShape(.rect) }
                .buttonStyle(.plain)
                .accessibilityHint("Shows these entries in History")
        } else {
            row
        }
    }

    private var row: some View {
        HStack(alignment: .top, spacing: 12) {
            CategoryIcon(category: category, size: 24).frame(width: 28)
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .firstTextBaseline) {
                    Text(category?.name ?? "Other").font(.tBodySemibold).lineLimit(1)
                    Spacer()
                    Text(Fmt.money(total.total)).font(.tBodySemibold).monospacedDigit()
                    if open != nil {
                        Image(systemName: "chevron.right").font(.app(11, .semibold)).foregroundStyle(Theme.faint)
                            .accessibilityHidden(true)
                    }
                }
                FractionBar(fraction: barFraction, color: Theme.category(category?.colorHex ?? "#9DB0C4"), height: 6)
                HStack {
                    Text("\(total.pct, format: .percent.precision(.fractionLength(0))) of \(shareOf)")
                        .foregroundStyle(Theme.sub)
                    Spacer()
                    CategoryChange(now: total.total, before: previous)
                }
                .font(.tFootnote)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
