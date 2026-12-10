import SwiftUI

/// Which account the money moves through: HDFC | BOB | Cash as one
/// segmented control when there are up to three, otherwise a menu.
struct AccountPicker: View {
    let accounts: [Account]
    @Binding var accountId: String
    let selected: Account?
    let isTransfer: Bool

    var body: some View {
        if accounts.count <= 3 {
            Picker(isTransfer ? "From account" : "Account", selection: selection) {
                ForEach(accounts) { a in Text(a.name).tag(a.id) }
            }
            .pickerStyle(.segmented)
            .frame(minHeight: 44)
        } else {
            AccountMenu(accounts: accounts, accountId: $accountId, selected: selected, isTransfer: isTransfer)
        }
    }

    /// Shows the account actually in use, even before one was ever picked.
    private var selection: Binding<String> {
        Binding(get: { selected?.id ?? accountId }, set: { id in
            Haptics.selection()
            accountId = id
        })
    }
}
