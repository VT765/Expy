import SwiftUI

/// Emoji, category/note, amount and account · time. Transfers show
/// "From → To" with a neutral, unsigned amount. A split shows its total,
/// with "You ₹X · Dhaval ₹Y · Priya ₹Z" underneath.
struct HistoryRow: View {
    let entry: Entry
    let category: ExpenseCategory?
    let accountName: String?
    let toAccountName: String?
    let byCategory: Bool
    /// Who a share is for ("Rahul +1" for several), who you lent to or
    /// borrowed from, or who paid you back.
    var personName: String?
    /// Every part of a split in order ("You" for mine); empty when not split.
    var split: [(name: String, amount: Double)] = []
    let open: () -> Void

    var body: some View {
        Button(action: open) {
          VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 14) {
                if entry.isTransfer {
                    TransferCircle()
                } else {
                    CategoryCircle(category: category)
                }
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(title).font(.tHeadline).lineLimit(1)
                        if entry.isForOthers || !split.isEmpty { OthersTag(name: personName) }
                    }
                    Text(subtitle).font(.tBody).foregroundStyle(Theme.sub).lineLimit(1)
                }
                // The title and note keep their room; the time line gives way first.
                .layoutPriority(1)
                Spacer(minLength: 8)
                VStack(alignment: .trailing, spacing: 2) {
                    Text(entry.isCredit ? "+" + Fmt.money(total) : Fmt.money(total)).font(.tHeadline).monospacedDigit()
                        // The amount is never squeezed; a long note truncates instead.
                        .lineLimit(1).fixedSize()
                        .foregroundStyle(entry.isTransfer ? Theme.sub : entry.isCredit ? Theme.positive : Theme.ink)
                    Text(detail).font(.tFootnote).foregroundStyle(Theme.sub).monospacedDigit().lineLimit(1)
                }
            }
            // A split's shares get the full width under the title, so they never truncate.
            if !split.isEmpty {
                SplitLine(parts: split)
                    .padding(.leading, 46 + 14)
            }
          }
            .padding(.horizontal, 12)
            .padding(.vertical, split.isEmpty ? 0 : 8)
            .frame(minHeight: 72)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spokenLabel)
        .accessibilityHint("Shows details. Swipe right to edit, left to delete.")
    }

    private var total: Double { split.isEmpty ? entry.amount : split.reduce(0) { $0 + $1.amount } }

    private var route: String { "\(accountName ?? "?") → \(toAccountName ?? "?")" }

    private var title: String {
        if entry.isTransfer { return route }
        if entry.isSettlement { return "\(personName ?? "Someone") paid back" }
        if entry.isLent { return personName.map { "Lent to \($0)" } ?? "Lent money" }
        if entry.isBorrowed { return personName.map { "Borrowed from \($0)" } ?? "Borrowed money" }
        if entry.isPayingBack { return personName.map { "Paid \($0) back" } ?? "Paid back" }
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
        var parts = [(entry.isCredit ? "Credit " : "Debit ") + Fmt.money(total), category?.name ?? "Other"]
        if !split.isEmpty {
            parts.append("split: " + split.map { "\($0.name == "You" ? "you" : $0.name) \(Fmt.money($0.amount))" }.joined(separator: ", "))
        } else if entry.isForOthers {
            parts.append("for \(personName ?? "others")")
        }
        if entry.isSettlement { parts = ["Repayment " + Fmt.money(entry.amount), "from \(personName ?? "someone")"] }
        if entry.isLent { parts = ["Lent " + Fmt.money(entry.amount), "to \(personName ?? "someone")"] }
        if entry.isBorrowed { parts = ["Borrowed " + Fmt.money(entry.amount), "from \(personName ?? "someone")"] }
        if entry.isPayingBack { parts = ["Paid back " + Fmt.money(entry.amount), "to \(personName ?? "someone")"] }
        if !entry.note.isEmpty { parts.append(entry.note) }
        if let accountName { parts.append(accountName) }
        parts.append(Fmt.time(entry.date))
        return parts.joined(separator: ", ")
    }
}
