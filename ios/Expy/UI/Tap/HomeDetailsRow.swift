import SwiftUI

/// Date, account and note: three matching pills on one line.
struct HomeDetailsRow: View {
    @Bindable var model: TapModel
    let accounts: [Account]
    @Binding var accountId: String
    let selectedAccount: Account?
    let openNote: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            DateMenu(model: model)
            if !accounts.isEmpty {
                AccountPicker(accounts: accounts, accountId: $accountId, selected: selectedAccount, isTransfer: model.isTransfer)
            }
            Spacer(minLength: 0)
            NoteButton(note: model.note, action: openNote)
                .frame(maxWidth: model.note.isEmpty ? nil : 150)
        }
        .padding(.horizontal, Theme.gutter)
    }
}
