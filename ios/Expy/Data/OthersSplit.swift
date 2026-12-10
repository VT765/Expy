import Foundation

/// Splitting one payment between me and others, in exact paise. Used by Tap
/// and by bank-message review. Unit-tested.
enum OthersSplit {
    /// My part and others' part of `total`. Nil `others` (or more than the
    /// total) means the whole amount was for others.
    static func split(total: Double, others: Double?) -> (mine: Double, others: Double) {
        let t = Money.paise(total)
        let o = min(t, others.map(Money.paise) ?? t)
        return (Money.rupees(t - o), Money.rupees(o))
    }

    /// Why an amount for others can't be saved, or nil when it can: it must be
    /// above zero and no more than the total. Empty (nil) is fine: all of it.
    static func error(total: Double, others: Double?) -> String? {
        guard let others else { return nil }
        if others <= 0 { return "Enter an amount above ₹0" }
        if total > 0 && others > total { return "Can't be more than \(Fmt.money(total))" }
        return nil
    }

    // MARK: - Several people

    /// My part and each person's share. One share keeps the rules above
    /// (nil = all of it); with several, each share is its own amount and I
    /// keep what's left.
    static func split(total: Double, shares: [Double?]) -> (mine: Double, shares: [Double]) {
        guard shares.count > 1 else {
            let one = split(total: total, others: shares.first ?? nil)
            return (one.mine, [one.others])
        }
        let t = Money.paise(total)
        let each = shares.map { Money.paise($0 ?? 0) }
        return (Money.rupees(max(0, t - each.reduce(0, +))), each.map(Money.rupees))
    }

    /// Why shares for several people can't be saved, or nil when they can.
    /// `people` holds who each share is for (the first may be nil: others).
    static func error(total: Double, shares: [Double?], people: [String?]) -> String? {
        guard shares.count > 1 else { return error(total: total, others: shares.first ?? nil) }
        if shares.contains(where: { $0 == nil }) { return "Enter each person's share, or tap Equal" }
        if shares.contains(where: { ($0 ?? 0) <= 0 }) { return "Each share must be above ₹0" }
        if people.dropFirst().contains(where: { $0 == nil }) { return "Pick who each share is for" }
        let picked = people.compactMap { $0 }
        if Set(picked).count != picked.count { return "Pick a different person for each share" }
        let sum = shares.reduce(0) { $0 + Money.paise($1 ?? 0) }
        if total > 0 && sum > Money.paise(total) { return "Shares add up to more than \(Fmt.money(total))" }
        return nil
    }

    /// An even split between me and `people` others: each person's share,
    /// rounded down to the paisa (I keep the odd paise).
    static func equalShare(total: Double, people: Int) -> Double {
        Money.rupees(Money.paise(total) / (max(1, people) + 1))
    }

    /// All of it for `people` others, none for me: each person's share,
    /// rounded down to the paisa (I keep the odd paise).
    static func theirShare(total: Double, people: Int) -> Double {
        Money.rupees(Money.paise(total) / max(1, people))
    }
}

/// One extra person in a split (beyond the first): who, and their share as typed.
struct ShareLine: Identifiable, Equatable {
    let id = UUID()
    var personId: String?
    var text = ""
}
