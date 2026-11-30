import Foundation

/// What people owe you, worked out from entries: each person's shares of
/// your expenses plus what you lent them, minus what they've paid back.
/// Deleted entries don't count.
enum PeopleLedger {
    /// Paise owed per person id (negative = you've been overpaid).
    static func owedPaise(_ entries: [Entry]) -> [String: Int] {
        entries.reduce(into: [:]) { out, e in
            guard e.deletedAt == nil, let id = e.personId else { return }
            if e.isForOthers || e.isLent { out[id, default: 0] += e.amountPaise }
            else if e.isSettlement { out[id, default: 0] -= e.amountPaise }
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

    /// A person's shares, loans and repayments, newest first.
    static func history(of personId: String, in entries: [Entry]) -> [Entry] {
        entries.filter { $0.deletedAt == nil && $0.personId == personId && ($0.isForOthers || $0.isLent || $0.isSettlement) }
            .sorted { $0.date > $1.date }
    }

    /// "Rahul owes you ₹640", "You're all square with Rahul" or "You owe Rahul ₹20".
    static func summary(name: String, owed: Double) -> String {
        if abs(owed) < 0.005 { return "All square with \(name)" }
        return owed > 0 ? "\(name) owes you \(Fmt.money(owed))" : "You owe \(name) \(Fmt.money(-owed))"
    }
}
