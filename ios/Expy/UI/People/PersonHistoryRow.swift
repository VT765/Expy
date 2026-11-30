import SwiftUI

/// One line in a person's history: a share you paid for them or money you
/// lent them (what they owe goes up), or money they paid back (it goes down).
struct PersonHistoryRow: View {
    let entry: Entry
    let categoryName: String?

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: entry.isSettlement ? "arrow.down.left" : "arrow.up.right")
                .font(.app(13, .semibold))
                .foregroundStyle(entry.isSettlement ? Theme.positive : Theme.sub)
                .frame(width: 28, height: 28)
                .background(Circle().fill(Theme.raised))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.app(15, .semibold)).lineLimit(1)
                Text(Fmt.shortDate(entry.date)).font(.tFootnote).foregroundStyle(Theme.sub)
            }
            Spacer(minLength: 8)
            Text((entry.isSettlement ? "−" : "+") + Fmt.money(entry.amount))
                .font(.app(15, .semibold)).monospacedDigit()
                .foregroundStyle(entry.isSettlement ? Theme.positive : Theme.ink)
        }
        .padding(.horizontal, 16).frame(minHeight: 56)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
    }

    private var title: String {
        if entry.isSettlement { return entry.note.isEmpty ? "Paid you back" : "Paid you back · \(entry.note)" }
        if entry.isLent { return entry.note.isEmpty ? "Lent" : "Lent · \(entry.note)" }
        return entry.note.isEmpty ? (categoryName ?? "Other") : entry.note
    }

    private var spoken: String {
        entry.isSettlement
            ? "Paid you back \(Fmt.money(entry.amount)), \(Fmt.shortDate(entry.date))"
            : entry.isLent ? "Lent \(Fmt.money(entry.amount)), \(Fmt.shortDate(entry.date))"
            : "Their share \(Fmt.money(entry.amount)), \(title), \(Fmt.shortDate(entry.date))"
    }
}
