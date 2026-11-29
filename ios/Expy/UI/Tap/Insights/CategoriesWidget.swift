import SwiftUI

/// Wide widget: this cycle's top categories with share bars.
struct CategoriesWidget: View {
    let snapshot: InsightsSnapshot
    let categories: [String: ExpenseCategory]

    var body: some View {
        WidgetCard(title: "Top categories · \(snapshot.cycleLabel)", icon: "square.grid.2x2.fill", tone: .teal) {
            if snapshot.categories.isEmpty {
                Text("No spending this cycle yet").font(.app(13)).foregroundStyle(Theme.faint)
            } else {
                VStack(spacing: 10) {
                    ForEach(snapshot.categories) { share in
                        let c = categories[share.categoryId]
                        VStack(spacing: 4) {
                            HStack(spacing: 8) {
                                CategoryIcon(category: c, size: 18)
                                Text(c?.name ?? "Other").font(.app(13, .semibold)).foregroundStyle(Theme.ink).lineLimit(1)
                                Spacer(minLength: 4)
                                Text(Fmt.money(share.total)).font(.app(13, .semibold)).monospacedDigit().foregroundStyle(Theme.ink)
                            }
                            FractionBar(fraction: share.share, color: Theme.highlight, height: 4)
                        }
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel("\(c?.name ?? "Other"), \(Fmt.money(share.total)), \(Int((share.share * 100).rounded())) percent")
                    }
                }
            }
        }
    }
}
