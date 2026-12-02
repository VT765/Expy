import SwiftUI

/// "You ₹238.36 · Dhaval ₹118 · Priya ₹118" under a split row.
struct SplitLine: View {
    /// Each part in order: "You" for my part, else the person's name.
    let parts: [(name: String, amount: Double)]

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "arrow.triangle.branch").font(.app(10, .semibold)).accessibilityHidden(true)
            Text(parts.map { "\($0.name) \(Fmt.money($0.amount))" }.joined(separator: " · ")).monospacedDigit()
        }
        .font(.tFootnote)
        .foregroundStyle(Theme.sub)
        .lineLimit(1)
    }
}
