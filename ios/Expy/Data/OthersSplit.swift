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
}
