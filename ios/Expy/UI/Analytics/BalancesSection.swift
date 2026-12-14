import SwiftUI

/// 1 · Every account added up, then a tile per account (HDFC, BOB, Cash).
struct BalancesSection: View {
    let accounts: [Account]
    let balances: [String: Double]

    private var total: Double { accounts.reduce(0) { $0 + (balances[$1.id] ?? 0) } }

    var body: some View {
        AnalyticsCard(title: "Balances", caption: "right now") {
            VStack(alignment: .leading, spacing: 2) {
                Text("All accounts").font(.app(13, .medium)).foregroundStyle(Theme.sub)
                Text(Fmt.money(total))
                    .font(.app(36, .semibold)).monospacedDigit()
                    .foregroundStyle(total < 0 ? Theme.danger : Theme.ink)
                    .contentTransition(.numericText())
                    .lineLimit(1).minimumScaleFactor(0.6)
            }
            .accessibilityElement(children: .combine)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 96), spacing: 8)], spacing: 8) {
                ForEach(accounts) { a in
                    let balance = balances[a.id] ?? 0
                    VStack(alignment: .leading, spacing: 4) {
                        Label(a.name, systemImage: a.symbol)
                            .font(.app(12, .medium)).foregroundStyle(Theme.sub).lineLimit(1)
                        Text(Fmt.money(balance)).font(.app(16, .semibold)).monospacedDigit()
                            .foregroundStyle(balance < 0 ? Theme.danger : Theme.ink)
                            .lineLimit(1).minimumScaleFactor(0.7)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Theme.raised))
                    .accessibilityElement(children: .combine)
                }
            }
            .padding(.top, 14)
        }
    }
}
