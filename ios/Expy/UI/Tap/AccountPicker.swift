import SwiftUI

/// "HDFC ▾": which account the money moves through, as a menu that
/// matches the date pill beside it.
struct AccountPicker: View {
    let accounts: [Account]
    @Binding var accountId: String
    let selected: Account?
    let isTransfer: Bool

    var body: some View {
        Menu {
            Picker(isTransfer ? "From account" : "Account", selection: selection) {
                ForEach(accounts) { a in Label(a.name, systemImage: a.symbol).tag(a.id) }
            }
        } label: {
            DetailPill(title: isTransfer ? "From \(selected?.name ?? "account")" : selected?.name ?? "Account",
                       systemImage: selected?.symbol ?? "banknote")
        }
        .accessibilityLabel("\(isTransfer ? "From account" : "Account"): \(selected?.name ?? "none")")
    }

    /// Shows the account actually in use, even before one was ever picked.
    private var selection: Binding<String> {
        Binding(get: { selected?.id ?? accountId }, set: { id in
            Haptics.selection()
            accountId = id
        })
    }
}
