import SwiftUI

/// What someone owes: positive in the brand colour, "Settled" when square,
/// and what you owe them in red.
struct OwedAmount: View {
    let owed: Double
    var font: Font = .app(16, .semibold)

    var body: some View {
        Group {
            if abs(owed) < 0.005 {
                Text("Settled").foregroundStyle(Theme.sub)
            } else {
                Text(Fmt.money(abs(owed))).foregroundStyle(owed > 0 ? Theme.positive : Theme.danger)
            }
        }
        .font(font)
        .monospacedDigit()
    }
}
