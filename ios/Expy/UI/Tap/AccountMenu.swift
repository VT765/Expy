import SwiftUI

/// The account the money moves through ("From …" for a transfer), as a menu.
struct AccountMenu: View {
    let accounts: [Account]
    @Binding var accountId: String
    let selected: Account?
    let isTransfer: Bool

    var body: some View {
        Menu {
            Picker(isTransfer ? "From account" : "Account", selection: $accountId) {
                ForEach(accounts) { a in Label(a.name, systemImage: a.symbol).tag(a.id) }
            }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: selected?.symbol ?? "banknote").font(.app(12, .semibold))
                Text(isTransfer ? "From \(selected?.name ?? "account")" : selected?.name ?? "Account")
                    .font(.app(14, .semibold)).lineLimit(1)
                Image(systemName: "chevron.up.chevron.down").font(.app(10, .bold)).foregroundStyle(Theme.sub)
            }
            .padding(.horizontal, 12).frame(minHeight: 36)
            .foregroundStyle(Theme.ink)
            .background(Capsule().fill(Theme.raised))
            .frame(minHeight: 44)
        }
        .accessibilityLabel("\(isTransfer ? "From account" : "Account"): \(selected?.name ?? "none")")
    }
}
