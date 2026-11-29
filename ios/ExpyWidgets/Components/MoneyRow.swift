import SwiftUI

/// A tiny label on the left and an amount on the right ("🏦 HDFC  ₹48,200").
/// Balances are privacy-sensitive, so they're hidden while the iPhone is locked.
struct MoneyRow: View {
    let label: String
    let amount: Double
    var icon: String?
    var isBalance = false

    var body: some View {
        HStack(spacing: 5) {
            if let icon {
                Image(systemName: icon)
                    .font(.app(10, .semibold))
                    .foregroundStyle(Theme.sub)
                    .frame(width: 13)
            }
            Text(label)
                .font(.app(11, .medium))
                .foregroundStyle(Theme.sub)
                .lineLimit(1)
            Spacer(minLength: 4)
            Text(Fmt.money(amount))
                .font(.app(12, .semibold))
                .monospacedDigit()
                .foregroundStyle(amount < 0 ? Theme.danger : Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .privacySensitive(isBalance)
        }
        .accessibilityElement(children: .combine)
    }
}
