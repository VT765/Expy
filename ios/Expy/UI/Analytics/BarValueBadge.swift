import SwiftUI

/// White value bubble above the selected bar.
struct BarValueBadge: View {
    let total: Double
    let visible: Bool

    var body: some View {
        Text(Fmt.compact(total))
            .font(.app(11, .bold))
            .padding(.horizontal, 6).padding(.vertical, 2)
            .background(Capsule().fill(Theme.accent))
            .foregroundStyle(Theme.onAccent)
            .opacity(visible ? 1 : 0)
    }
}
