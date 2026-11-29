import SwiftUI

/// Shown when nothing was logged in the period, with a shortcut back to the
/// previous one.
struct EmptyPeriodCard: View {
    let rangeLabel: String
    let isCurrent: Bool
    /// Steps back a period; nil for custom ranges.
    var showPrevious: (() -> Void)?

    var body: some View {
        ContentUnavailableView {
            Label(isCurrent ? "Nothing logged yet" : "Nothing logged", systemImage: "chart.bar.xaxis")
        } description: {
            Text(isCurrent ? "Expenses you add will show up here as you go."
                           : "There are no entries in \(rangeLabel).")
        } actions: {
            if let showPrevious {
                Button("See the previous period", action: showPrevious)
                    .buttonStyle(.bordered)
                    .tint(Theme.highlight)
            }
        }
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: Theme.cardRadius).fill(Theme.card))
        .padding(.top, 12)
    }
}
