import SwiftData
import SwiftUI

/// Mid-size card with an entry's details: icon, amount, what, where, when,
/// note. A split shows its total and everyone's share; editing or deleting
/// it covers every part. Edit or delete from here, or swipe the row to show its
/// Edit and Delete buttons.
struct EntryDetailCard: View {
    let entry: Entry
    let edit: () -> Void
    let close: () -> Void
    @Query private var categories: [ExpenseCategory]
    @Query private var accounts: [Account]
    @Query private var people: [Person]
    @State private var confirmingDelete = false

    /// Every part of a split (mine first), or just this entry.
    private var parts: [Entry] { DataStore.shared.splitParts(of: entry) }
    private var theirs: Entry? { parts.count > 1 ? parts.first { $0.forOthers } : nil }
    private var personName: String? { name((theirs ?? entry).personId) }
    private func name(_ id: String?) -> String? { id.flatMap { id in people.first { $0.id == id }?.name } }

    private var category: ExpenseCategory? { categories.first { $0.id == entry.categoryId } }
    private func accountName(_ id: String?) -> String? { id.flatMap { id in accounts.first { $0.id == id }?.name } }

    var body: some View {
        let parts = parts
        let total = parts.map(\.amount).reduce(0, +)
        VStack(spacing: 18) {
            VStack(spacing: 10) {
                if entry.isTransfer { TransferCircle(size: 56) } else { CategoryCircle(category: category, size: 56) }
                Text(entry.isTransfer ? "Transfer" : entry.isSettlement ? "Repayment" : category?.name ?? "Other").font(.tBodySemibold).foregroundStyle(Theme.sub)
                Text((entry.isCredit ? "+" : "") + Fmt.money(total))
                    .font(.app(38, .bold))
                    .foregroundStyle(entry.isCredit ? Theme.positive : Theme.ink)
                    .lineLimit(1).minimumScaleFactor(0.6)
                if !entry.note.isEmpty {
                    Text(entry.note).font(.tBody).foregroundStyle(Theme.ink).multilineTextAlignment(.center).lineLimit(3)
                }
            }
            if parts.count > 1 {
                VStack(spacing: 10) {
                    ForEach(parts) { p in
                        SummaryLine(label: p.forOthers ? "\(name(p.personId) ?? "Others")'s share" : "Your share",
                                    value: Fmt.money(p.amount))
                    }
                }
                .padding(14)
                .background(RoundedRectangle(cornerRadius: 16).strokeBorder(Theme.well, lineWidth: 1))
                .accessibilityElement(children: .combine)
            }
            VStack(spacing: 10) {
                SummaryLine(label: "Type", value: typeText)
                if entry.isTransfer {
                    SummaryLine(label: "From", value: accountName(entry.accountId) ?? "—")
                    SummaryLine(label: "To", value: accountName(entry.toAccountId) ?? "—")
                } else {
                    SummaryLine(label: "Account", value: accountName(entry.accountId) ?? "—")
                }
                SummaryLine(label: "Date", value: entry.date.formatted(date: .abbreviated, time: .shortened))
                if entry.isForOthers && parts.count == 1 { SummaryLine(label: "For", value: personName ?? "Others") }
                if entry.isLent { SummaryLine(label: "Lent to", value: personName ?? "—") }
                if entry.isBorrowed { SummaryLine(label: "Borrowed from", value: personName ?? "—") }
                if entry.isPayingBack { SummaryLine(label: "Paid back to", value: personName ?? "—") }
                if entry.isSettlement { SummaryLine(label: "From", value: personName ?? "—") }
                if entry.recurringRuleId != nil { SummaryLine(label: "Added by", value: "Recurring") }
            }
            .padding(14)
            .background(RoundedRectangle(cornerRadius: 16).fill(Theme.raised))
            HStack(spacing: 10) {
                PrimaryButton(title: "Delete", role: .destructive, icon: "trash") { confirmingDelete = true }
                PrimaryButton(title: "Edit", role: .secondary, icon: "pencil", action: edit)
            }
        }
        .padding(20)
        .frame(maxWidth: 380)
        .background(RoundedRectangle(cornerRadius: 28).fill(Theme.card))
        .overlay(RoundedRectangle(cornerRadius: 28).strokeBorder(Theme.well, lineWidth: 1))
        .shadow(color: Theme.shadow.opacity(0.4), radius: 30, y: 12)
        .padding(.horizontal, 20)
        .confirmationDialog("Delete \(Fmt.money(total))?", isPresented: $confirmingDelete, titleVisibility: .visible) {
            Button(parts.count > 1 ? "Delete Whole Split" : "Delete Entry", role: .destructive, action: delete)
            Button("Cancel", role: .cancel) {}
        } message: {
            Text(parts.count > 1 ? "All \(parts.count) parts of the split go. You can undo right after." : "You can undo right after.")
        }
    }

    private var typeText: String {
        switch entry.kind {
        case .expense: entry.isLent ? "Lent · not spending" : entry.isPayingBack ? "Paid back · not spending" : theirs != nil ? "Debit · split" : entry.forOthers ? "Debit · for others" : "Debit"
        case .credit: entry.isBorrowed ? "Borrowed · not income" : entry.settlement ? "Repayment · not income" : "Credit"
        case .transfer: "Transfer"
        }
    }

    private func delete() {
        let removed = parts
        DataStore.shared.deleteEntries(removed)
        Haptics.soft()
        ToastCenter.shared.show(removed.count > 1 ? "Split deleted" : "Entry deleted",
                                action: ("Undo", { DataStore.shared.restoreEntries(removed) }))
        close()
    }
}
