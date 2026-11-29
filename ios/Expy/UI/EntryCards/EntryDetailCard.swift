import SwiftData
import SwiftUI

/// Mid-size card with an entry's details: icon, amount, what, where, when,
/// note. Edit or delete from here, or swipe the row (right edits, left deletes).
struct EntryDetailCard: View {
    let entry: Entry
    let edit: () -> Void
    let close: () -> Void
    @Query private var categories: [ExpenseCategory]
    @Query private var accounts: [Account]
    @Query private var people: [Person]

    private var personName: String? { entry.personId.flatMap { id in people.first { $0.id == id }?.name } }

    private var category: ExpenseCategory? { categories.first { $0.id == entry.categoryId } }
    private func accountName(_ id: String?) -> String? { id.flatMap { id in accounts.first { $0.id == id }?.name } }

    var body: some View {
        VStack(spacing: 18) {
            VStack(spacing: 10) {
                if entry.isTransfer { TransferCircle(size: 56) } else { CategoryCircle(category: category, size: 56) }
                Text(entry.isTransfer ? "Transfer" : entry.isSettlement ? "Repayment" : category?.name ?? "Other").font(.tBodySemibold).foregroundStyle(Theme.sub)
                Text((entry.isCredit ? "+" : "") + Fmt.money(entry.amount))
                    .font(.app(38, .bold))
                    .foregroundStyle(entry.isCredit ? Theme.positive : Theme.ink)
                    .lineLimit(1).minimumScaleFactor(0.6)
                if !entry.note.isEmpty {
                    Text(entry.note).font(.tBody).foregroundStyle(Theme.ink).multilineTextAlignment(.center).lineLimit(3)
                }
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
                if entry.isForOthers { SummaryLine(label: "For", value: personName ?? "Others") }
                if entry.isSettlement { SummaryLine(label: "From", value: personName ?? "—") }
                if entry.recurringRuleId != nil { SummaryLine(label: "Added by", value: "Recurring") }
            }
            .padding(14)
            .background(RoundedRectangle(cornerRadius: 16).fill(Theme.raised))
            HStack(spacing: 10) {
                PrimaryButton(title: "Delete", role: .destructive, icon: "trash", action: delete)
                PrimaryButton(title: "Edit", role: .secondary, icon: "pencil", action: edit)
            }
        }
        .padding(20)
        .frame(maxWidth: 380)
        .background(RoundedRectangle(cornerRadius: 28).fill(Theme.card))
        .overlay(RoundedRectangle(cornerRadius: 28).strokeBorder(Theme.well, lineWidth: 1))
        .shadow(color: Theme.shadow.opacity(0.4), radius: 30, y: 12)
        .padding(.horizontal, 20)
    }

    private var typeText: String {
        switch entry.kind {
        case .expense: entry.forOthers ? "Debit · for others" : "Debit"
        case .credit: entry.settlement ? "Repayment · not income" : "Credit"
        case .transfer: "Transfer"
        }
    }

    private func delete() {
        let e = entry
        DataStore.shared.deleteEntry(e)
        Haptics.soft()
        ToastCenter.shared.show("Entry deleted", action: ("Undo", { DataStore.shared.restoreEntry(e) }))
        close()
    }
}
