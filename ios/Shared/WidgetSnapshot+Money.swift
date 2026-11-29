import Foundation

/// Balances and the category pie for the Summary widget. Kept here so they're
/// unit-tested with the app (the widget extension has no test target).
extension WidgetSnapshot {
    /// The id of the pie's catch-all slice.
    static let otherSliceId = "other"

    /// Money in cash accounts, or nil without one.
    var cashInHand: Double? {
        let cash = accounts.filter(\.isCash)
        return cash.isEmpty ? nil : cash.reduce(0) { $0 + $1.balance }
    }

    var bankAccounts: [WidgetAccount] { accounts.filter { !$0.isCash } }

    /// Every bank account together, or nil without one.
    var bankTotal: Double? {
        bankAccounts.isEmpty ? nil : bankAccounts.reduce(0) { $0 + $1.balance }
    }

    /// Up to `limit` rows, cash first. With more accounts than that, the last
    /// row sums the rest ("+2 more").
    func balanceRows(limit: Int) -> [WidgetAccount] {
        let sorted = accounts.filter(\.isCash) + bankAccounts
        guard sorted.count > limit, limit > 0 else { return sorted }
        let rest = sorted.dropFirst(limit - 1)
        return Array(sorted.prefix(limit - 1))
            + [WidgetAccount(id: "more", name: "+\(rest.count) more", isCash: false, balance: rest.reduce(0) { $0 + $1.balance })]
    }

    /// This cycle's spending in the pie.
    var sliceTotal: Double { categorySlices.reduce(0) { $0 + ($1.amount ?? 0) } }

    /// "Food 30%", for the legend and VoiceOver.
    func sliceShare(_ slice: WidgetCategory) -> Double {
        sliceTotal > 0 ? (slice.amount ?? 0) / sliceTotal : 0
    }

    /// "Spending by category: Food ₹5,200, 30 percent; …" or "No spending yet this month".
    var pieDescription: String {
        guard sliceTotal > 0 else { return "No spending yet this month" }
        let parts = categorySlices.map { "\($0.name) \(Fmt.money($0.amount ?? 0)), \(Int((sliceShare($0) * 100).rounded())) percent" }
        return "Spending by category this month: " + parts.joined(separator: "; ")
    }
}
