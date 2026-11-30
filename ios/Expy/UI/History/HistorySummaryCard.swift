import SwiftUI

/// Spent | Received. Day / category grouping lives in the filters menu.
struct HistorySummaryCard: View {
    /// My spending only.
    let spent: Double
    let received: Double
    let othersSpent: Double

    var body: some View {
        HStack(spacing: 0) {
            SummaryStat(label: othersSpent > 0 ? "My spending" : "Spent", value: Fmt.money(spent), color: Theme.ink)
            Rectangle().fill(Theme.well).frame(width: 0.5, height: 30)
            SummaryStat(label: "Received", value: Fmt.money(received), color: Theme.positive)
        }
        .padding(.vertical, 12).padding(.horizontal, 14)
        .background(RoundedRectangle(cornerRadius: 16).fill(Theme.card))
    }
}
