import SwiftUI

/// One line in a person's history: a share you paid for them, money you
/// lent them or paid them back (what they owe goes up), or money they paid
/// back or lent you (it goes down).
struct PersonHistoryRow: View {
    let entry: Entry
    let categoryName: String?

    /// Money that came in from them: lowers what they owe.
    private var incoming: Bool { entry.kind == .credit && entry.settlement }

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: incoming ? "arrow.down.left" : "arrow.up.right")
                .font(.app(13, .semibold))
                .foregroundStyle(incoming ? Theme.positive : Theme.sub)
                .frame(width: 28, height: 28)
                .background(Circle().fill(Theme.raised))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.app(15, .semibold)).lineLimit(1)
                Text(Fmt.shortDate(entry.date)).font(.tFootnote).foregroundStyle(Theme.sub)
            }
            Spacer(minLength: 8)
            Text((incoming ? "−" : "+") + Fmt.money(entry.amount))
                .font(.app(15, .semibold)).monospacedDigit()
                .foregroundStyle(incoming ? Theme.positive : Theme.ink)
        }
        .padding(.horizontal, 16).frame(minHeight: 56)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
    }

    private var title: String {
        if entry.isSettlement { return entry.note.isEmpty ? "Paid you back" : "Paid you back · \(entry.note)" }
        if entry.isLent { return entry.note.isEmpty ? "Lent" : "Lent · \(entry.note)" }
        if entry.isBorrowed { return entry.note.isEmpty ? "You borrowed" : "You borrowed · \(entry.note)" }
        if entry.isPayingBack { return entry.note.isEmpty ? "You paid back" : "You paid back · \(entry.note)" }
        return entry.note.isEmpty ? (categoryName ?? "Other") : entry.note
    }

    private var spoken: String {
        entry.isSettlement
            ? "Paid you back \(Fmt.money(entry.amount)), \(Fmt.shortDate(entry.date))"
            : entry.isLent ? "Lent \(Fmt.money(entry.amount)), \(Fmt.shortDate(entry.date))"
            : entry.isBorrowed ? "You borrowed \(Fmt.money(entry.amount)), \(Fmt.shortDate(entry.date))"
            : entry.isPayingBack ? "You paid back \(Fmt.money(entry.amount)), \(Fmt.shortDate(entry.date))"
            : "Their share \(Fmt.money(entry.amount)), \(title), \(Fmt.shortDate(entry.date))"
    }
}
