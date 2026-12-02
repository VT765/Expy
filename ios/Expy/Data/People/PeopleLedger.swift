import Foundation

/// What people owe you, worked out from entries: each person's shares of
/// your expenses, what you lent them and what you paid back to them, minus
/// what they paid back and what you borrowed from them. Negative means you
/// owe them. Deleted entries don't count.
enum PeopleLedger {
    /// Paise owed per person id (negative = you've been overpaid).
    static func owedPaise(_ entries: [Entry]) -> [String: Int] {
        entries.reduce(into: [:]) { out, e in
            guard e.deletedAt == nil, let id = e.personId else { return }
            // Money out to them (a share, a loan, paying them back) raises it;
            // money in from them (a repayment, a borrow) lowers it.
            if e.isForOthers || (e.kind == .expense && e.settlement) { out[id, default: 0] += e.amountPaise }
            else if e.kind == .credit && e.settlement { out[id, default: 0] -= e.amountPaise }
        }
    }

    /// Rupees one person owes you.
    static func owed(by personId: String, in entries: [Entry]) -> Double {
        Money.rupees(owedPaise(entries)[personId] ?? 0)
    }

    /// Everything owed to you by the given people (overpayments don't offset others' debts).
    static func totalOwed(_ entries: [Entry], people: [Person]) -> Double {
        let owed = owedPaise(entries)
        return Money.rupees(people.reduce(0) { $0 + max(0, owed[$1.id] ?? 0) })
    }

    /// Everything you owe the given people.
    static func totalYouOwe(_ entries: [Entry], people: [Person]) -> Double {
        let owed = owedPaise(entries)
        return Money.rupees(people.reduce(0) { $0 + max(0, -(owed[$1.id] ?? 0)) })
    }

    /// A person's shares, loans, borrows and repayments, newest first.
    static func history(of personId: String, in entries: [Entry]) -> [Entry] {
        entries.filter { $0.deletedAt == nil && $0.personId == personId && ($0.isForOthers || $0.settlement) }
            .sorted { $0.date > $1.date }
    }

    /// "Rahul owes you ₹640", "You're all square with Rahul" or "You owe Rahul ₹20".
    static func summary(name: String, owed: Double) -> String {
        if abs(owed) < 0.005 { return "All square with \(name)" }
        return owed > 0 ? "\(name) owes you \(Fmt.money(owed))" : "You owe \(name) \(Fmt.money(-owed))"
    }
}
