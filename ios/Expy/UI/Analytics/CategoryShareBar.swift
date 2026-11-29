import SwiftUI

/// Where the money went, at a glance: one bar split by category (the top
/// five plus "Everything else"), each segment in its category's colour,
/// with a key underneath. The ranked list below carries the exact figures.
struct CategoryShareBar: View {
    let totals: [CategoryTotal]
    let categories: [String: ExpenseCategory]

    private struct Segment: Identifiable {
        let id: String
        let name: String
        let share: Double
        let color: Color
    }

    private var segments: [Segment] {
        let top = totals.prefix(5).map {
            Segment(id: $0.categoryId, name: categories[$0.categoryId]?.name ?? "Other", share: $0.pct,
                    color: Theme.category(categories[$0.categoryId]?.colorHex ?? "#9DB0C4"))
        }
        let rest = totals.dropFirst(5).reduce(0) { $0 + $1.pct }
        return rest > 0.001 ? top + [Segment(id: "_rest", name: "Everything else", share: rest, color: Theme.chartMuted)] : top
    }

    var body: some View {
        let segs = segments
        VStack(alignment: .leading, spacing: 12) {
            FractionStack(shares: segs.map(\.share)) {
                ForEach(segs) { s in
                    Rectangle().fill(s.color)
                }
            }
            .frame(height: 14)
            .clipShape(.capsule)
            .accessibilityHidden(true)
            FlowLayout(spacing: 10) {
                ForEach(segs) { s in
                    HStack(spacing: 5) {
                        Circle().fill(s.color).frame(width: 8, height: 8)
                        Text(s.name).foregroundStyle(Theme.ink)
                        Text(s.share, format: .percent.precision(.fractionLength(0))).foregroundStyle(Theme.sub)
                    }
                    .font(.app(12, .medium))
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }
}
