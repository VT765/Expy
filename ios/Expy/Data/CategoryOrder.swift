import Foundation

/// Orders category chips: most entries in the last 60 days first, ties in
/// the user's own order. Shared by Tap and bank-message review.
enum CategoryOrder {
    static func byUsage(_ categories: [ExpenseCategory], counts: [String: Int]) -> [ExpenseCategory] {
        categories.enumerated()
            .sorted { a, b in
                let ca = counts[a.element.id] ?? 0, cb = counts[b.element.id] ?? 0
                return ca != cb ? ca > cb : a.offset < b.offset
            }
            .map(\.element)
    }
}
