import SwiftUI

/// "You ₹238.36 · Dhaval ₹118" under a split row and on its cards.
struct SplitLine: View {
    let mine: Double
    let theirs: Double
    let name: String

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "arrow.triangle.branch").font(.app(10, .semibold)).accessibilityHidden(true)
            Text("You \(Fmt.money(mine)) · \(name) \(Fmt.money(theirs))").monospacedDigit()
        }
        .font(.tFootnote)
        .foregroundStyle(Theme.sub)
        .lineLimit(1)
    }
}
