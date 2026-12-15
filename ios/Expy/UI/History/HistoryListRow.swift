import SwiftUI

/// A History row: tap for the detail card; swipe to show Edit and Delete
/// buttons, or long-press for more. Swipes only reveal buttons, and deleting
/// always asks first in a system confirmation, so a stray swipe can't remove
/// an entry; Undo still follows. A horizontal swipe that starts on a
/// row belongs to the row; elsewhere it changes page.
struct HistoryListRow: View {
    let entry: Entry
    let category: ExpenseCategory?
    let accountName: String?
    let toAccountName: String?
    var personName: String?
    /// The other parts, when this row is a split (`entry` is my part if I have one).
    var partners: [Entry] = []
    /// Every part's name and amount, for the split line.
    var split: [(name: String, amount: Double)] = []
    let accounts: [Account]
    let byCategory: Bool
    @Environment(\.entryCards) private var entryCards
    @State private var makingRecurring = false
    @State private var confirmingDelete = false

    var body: some View {
        SwipeRow(edit: edit, delete: askToDelete) {
            HistoryRow(entry: entry, category: category, accountName: accountName, toAccountName: toAccountName, byCategory: byCategory,
                       personName: personName, split: split, open: showDetails)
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
                if entry.kind == .expense && partners.isEmpty && !entry.settlement {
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
                Button("Delete", systemImage: "trash", role: .destructive, action: askToDelete)
            }
            .confirmationDialog(deleteTitle, isPresented: $confirmingDelete, titleVisibility: .visible) {
                Button(partners.isEmpty ? "Delete Entry" : "Delete Whole Split", role: .destructive, action: delete)
                Button("Cancel", role: .cancel) {}
            } message: {
                Text(deleteMessage)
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

    /// Every part of a split, or just this entry.
    private var parts: [Entry] { [entry] + partners }

    private func move(to accountId: String) { parts.forEach { DataStore.shared.moveEntry($0, toAccount: accountId) } }

    private func duplicate() {
        let copies = DataStore.shared.duplicateSplit(parts)
        Haptics.success()
        ToastCenter.shared.show("Logged again · \(Fmt.money(copies.map(\.amount).reduce(0, +)))",
                                action: ("Undo", { DataStore.shared.deleteEntries(copies) }))
    }

    private func askToDelete() {
        Haptics.selection()
        confirmingDelete = true
    }

    /// "Delete ₹450 · Food?"
    private var deleteTitle: String {
        let total = parts.reduce(0) { $0 + $1.amount }
        return "Delete \(Fmt.money(total)) · \(category?.name ?? "entry")?"
    }

    private var deleteMessage: String {
        let when = entry.date.formatted(.dateTime.day().month(.abbreviated).hour().minute())
        let note = entry.note.isEmpty ? "" : "“\(entry.note)”, "
        return partners.isEmpty ? "\(note)\(when). You can undo right after."
            : "\(note)\(when). All \(parts.count) parts of the split go. You can undo right after."
    }

    private func delete() {
        let removed = parts
        DataStore.shared.deleteEntries(removed)
        Haptics.soft()
        ToastCenter.shared.show(removed.count > 1 ? "Split deleted" : "Entry deleted",
                                action: ("Undo", { DataStore.shared.restoreEntries(removed) }))
    }
}
