import SwiftUI

/// Emoji, category/note, amount and account · time. Transfers show
/// "From → To" with a neutral, unsigned amount.
struct HistoryRow: View {
    let entry: Entry
    let category: ExpenseCategory?
    let accountName: String?
    let toAccountName: String?
    let byCategory: Bool
    /// Who a share is for, or who paid you back.
    var personName: String?
    let open: () -> Void

    var body: some View {
        Button(action: open) {
            HStack(spacing: 14) {
                if entry.isTransfer {
                    TransferCircle()
                } else {
                    CategoryCircle(category: category)
                }
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(title).font(.tHeadline).lineLimit(1)
                        if entry.isForOthers { OthersTag(name: personName) }
                    }
                    Text(subtitle).font(.tBody).foregroundStyle(Theme.sub).lineLimit(1)
                }
                Spacer(minLength: 8)
                VStack(alignment: .trailing, spacing: 2) {
                    Text(entry.isCredit ? "+" + Fmt.money(entry.amount) : Fmt.money(entry.amount)).font(.tHeadline).monospacedDigit()
                        .foregroundStyle(entry.isTransfer ? Theme.sub : entry.isCredit ? Theme.positive : Theme.ink)
                    Text(detail).font(.tFootnote).foregroundStyle(Theme.sub).monospacedDigit().lineLimit(1)
                }
            }
            .padding(.horizontal, 12)
            .frame(minHeight: 72)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spokenLabel)
        .accessibilityHint("Shows details. Swipe right to edit, left to delete.")
    }

    private var route: String { "\(accountName ?? "?") → \(toAccountName ?? "?")" }

    private var title: String {
        if entry.isTransfer { return route }
        if entry.isSettlement { return "\(personName ?? "Someone") paid you back" }
        return byCategory && !entry.note.isEmpty ? entry.note : (category?.name ?? "Other")
    }

    private var subtitle: String {
        if entry.isTransfer { return entry.note.isEmpty ? "Transfer" : entry.note }
        if byCategory { return entry.isCredit ? "Credit" : "Debit" }
        // No note: the account fills the line instead of leaving it blank.
        return entry.note.isEmpty ? (accountName ?? " ") : entry.note
    }

    /// The account is already the subtitle, so the detail line skips it.
    private var accountInSubtitle: Bool { !byCategory && !entry.isTransfer && entry.note.isEmpty && accountName != nil }

    private var detail: String {
        let when = (entry.recurringRuleId == nil ? "" : "↻ ")
            + (byCategory ? "\(Fmt.shortDate(entry.date)), \(Fmt.time(entry.date))" : Fmt.time(entry.date))
        return (entry.isTransfer || accountInSubtitle ? [when] : [accountName, when]).compactMap { $0 }.joined(separator: " · ")
    }

    /// "Debit ₹80, Food, Panipuri, HDFC Bank, 10:40 PM".
    private var spokenLabel: String {
        if entry.isTransfer {
            return ["Transfer \(Fmt.money(entry.amount)) from \(accountName ?? "unknown") to \(toAccountName ?? "unknown")",
                    entry.note, Fmt.time(entry.date)].filter { !$0.isEmpty }.joined(separator: ", ")
        }
        var parts = [(entry.isCredit ? "Credit " : "Debit ") + Fmt.money(entry.amount), category?.name ?? "Other"]
        if entry.isForOthers { parts.append("for \(personName ?? "others")") }
        if entry.isSettlement { parts = ["Repayment " + Fmt.money(entry.amount), "from \(personName ?? "someone")"] }
        if !entry.note.isEmpty { parts.append(entry.note) }
        if let accountName { parts.append(accountName) }
        parts.append(Fmt.time(entry.date))
        return parts.joined(separator: ", ")
    }
}
