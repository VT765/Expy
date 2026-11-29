import SwiftUI

/// A History row: tap for the detail card, swipe right to edit, swipe left
/// to delete (with Undo), long-press for more. A horizontal swipe that starts
/// on a row belongs to the row; elsewhere it changes page.
struct HistoryListRow: View {
    let entry: Entry
    let category: ExpenseCategory?
    let accountName: String?
    let toAccountName: String?
    var personName: String?
    let accounts: [Account]
    let byCategory: Bool
    @Environment(\.entryCards) private var entryCards
    @State private var makingRecurring = false

    var body: some View {
        SwipeRow(edit: edit, delete: delete) {
            HistoryRow(entry: entry, category: category, accountName: accountName, toAccountName: toAccountName, byCategory: byCategory,
                       personName: personName, open: showDetails)
                .padding(.horizontal, Theme.gutter)
                .background(Theme.canvas)
        }
            .listRowBackground(Theme.canvas)
            .listRowInsets(EdgeInsets())
            .listRowSeparatorTint(Theme.well)
            .contextMenu {
                Button("Edit", systemImage: "pencil", action: edit)
                Button("Log again now", systemImage: "plus.square.on.square", action: duplicate)
                Button("Make recurring…", systemImage: "arrow.triangle.2.circlepath", action: makeRecurring)
                if entry.kind == .expense {
                    Button(entry.forOthers ? "Switch to Me" : "Switch to Others",
                           systemImage: entry.forOthers ? "person" : "person.2", action: switchForWhom)
                }
                if !accounts.isEmpty && !entry.isTransfer {
                    Menu("Move to account", systemImage: "arrow.left.arrow.right") {
                        ForEach(accounts) { a in
                            Button { move(to: a.id) } label: {
                                if entry.accountId == a.id { Label(a.name, systemImage: "checkmark") } else { Text(a.name) }
                            }
                        }
                    }
                }
                Divider()
                Button("Delete", systemImage: "trash", role: .destructive, action: delete)
            }
            .sheet(isPresented: $makingRecurring) { RecurringRuleEditor(target: .new(template: entry)) }
    }

    private func makeRecurring() { makingRecurring = true }
    private func showDetails() { entryCards?.show(entry) }
    private func edit() { entryCards?.edit(entry) }

    private func switchForWhom() {
        let toOthers = !entry.forOthers
        DataStore.shared.setForOthers(entry, toOthers)
        Haptics.selection()
        ToastCenter.shared.show(toOthers ? "Moved to Others" : "Moved to Me")
    }

    private func move(to accountId: String) { DataStore.shared.moveEntry(entry, toAccount: accountId) }

    private func duplicate() {
        let copy = DataStore.shared.duplicateEntry(entry)
        Haptics.success()
        ToastCenter.shared.show("Logged again · \(Fmt.money(copy.amount))",
                                action: ("Undo", { DataStore.shared.deleteEntry(copy) }))
    }

    private func delete() {
        let e = entry
        DataStore.shared.deleteEntry(e)
        Haptics.soft()
        ToastCenter.shared.show("Entry deleted", action: ("Undo", { DataStore.shared.restoreEntry(e) }))
    }
}
