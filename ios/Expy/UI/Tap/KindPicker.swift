import SwiftUI

/// Debit | Credit | Transfer as the iOS segmented control. Transfer only
/// appears with two or more accounts.
struct KindPicker: View {
    @Binding var kind: TransactionKind
    let allowsTransfer: Bool

    var body: some View {
        Picker("Type", selection: $kind) {
            Text("Debit").tag(TransactionKind.expense)
            Text("Credit").tag(TransactionKind.credit)
            if allowsTransfer { Text("Transfer").tag(TransactionKind.transfer) }
        }
        .pickerStyle(.segmented)
        .sensoryFeedback(.selection, trigger: kind)
    }
}
