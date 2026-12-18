import Foundation

/// Toasts after acting on a bank-message suggestion, each with Undo:
/// Undo deletes what was added and puts the suggestion back on the list.
@MainActor
enum ReviewToast {
    /// "₹214 · Groceries" (" · ₹107 for others" when split).
    static func added(_ s: Suggestion, entries: [Entry], categoryName: String?) {
        var message = "\(s.kind == .credit ? "+" : "")\(Fmt.money(s.amount)) · \(categoryName ?? "Other")"
        if let role = PersonRole(kind: s.kind, categoryId: s.categoryId), let name = s.personId.flatMap(DataStore.shared.person)?.name {
            message = switch role {
            case .lent: "Lent \(Fmt.money(s.amount)) to \(name)"
            case .borrowed: "Borrowed \(Fmt.money(s.amount)) from \(name)"
            case .paidBack: "Paid \(name) back \(Fmt.money(s.amount))"
            }
        }
        if s.isForOthers {
            let shares = s.shares
            let parts = OthersSplit.split(total: s.amount, shares: shares.map(\.amount))
            let whom = s.personId.flatMap(DataStore.shared.person)?.name ?? "others"
            message += shares.count > 1 ? " · split with \(shares.count) people"
                : parts.mine > 0 ? " · \(Fmt.money(s.amount - parts.mine)) for \(whom)" : " · for \(whom)"
        }
        ToastCenter.shared.show(message, action: ("Undo", { undo(entries, restoring: [s]) }))
    }

    /// "Added 3 entries".
    static func addedAll(_ batch: [(suggestion: Suggestion, entries: [Entry])]) {
        guard !batch.isEmpty else { return }
        let n = batch.count
        ToastCenter.shared.show("Added \(n) \(n == 1 ? "entry" : "entries")",
                                action: ("Undo", { undo(batch.flatMap(\.entries), restoring: batch.map(\.suggestion)) }))
    }

    static func dismissed(_ s: Suggestion) {
        ToastCenter.shared.show("Dismissed \(Fmt.money(s.amount))", action: ("Undo", { undo([], restoring: [s]) }))
    }

    private static func undo(_ entries: [Entry], restoring suggestions: [Suggestion]) {
        entries.forEach(DataStore.shared.deleteEntry)
        suggestions.reversed().forEach(ReviewInbox.shared.restore)
        Haptics.soft()
    }
}
