import SwiftUI

/// Two tiles side by side: "Owed to you" in green, "You owe" in red (paise).
struct OwedOweTiles: View {
    let owedToYou: Int
    let youOwe: Int

    var body: some View {
        HStack(spacing: 10) {
            tile("Owed to you", owedToYou, color: Theme.positive)
            tile("You owe", youOwe, color: Theme.danger)
        }
    }

    private func tile(_ title: String, _ paise: Int, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.app(13)).foregroundStyle(color)
            Text(Fmt.money(Money.rupees(paise))).font(.app(20, .bold)).monospacedDigit()
                .foregroundStyle(color).lineLimit(1).minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 14).fill(color.opacity(0.12)))
        .accessibilityElement(children: .combine)
    }
}
