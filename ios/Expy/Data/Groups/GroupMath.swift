import Foundation

/// Totals and balances for split groups. A balance is what a member gets
/// back: what they paid minus their shares. Positive = owed to them,
/// negative = they owe. All amounts are paise.
enum GroupMath {
    /// Each member's balance in one group (you are `GroupMember.me`).
    static func balances(_ bills: [GroupBill]) -> [String: Int] {
        var out: [String: Int] = [:]
        for b in bills {
            out[b.payerId, default: 0] += b.amountPaise
            for (m, s) in b.shares { out[m, default: 0] -= s }
        }
        return out
    }

    /// What the group spent (settlements left out).
    static func total(_ bills: [GroupBill]) -> Int {
        bills.filter { !$0.isSettlement }.reduce(0) { $0 + $1.amountPaise }
    }

    /// My part of what the group spent.
    static func myShare(_ bills: [GroupBill]) -> Int {
        bills.filter { !$0.isSettlement }.reduce(0) { $0 + $1.myShare }
    }

    /// What I paid for the group (settlements left out).
    static func iPaid(_ bills: [GroupBill]) -> Int {
        bills.filter { !$0.isSettlement && $0.payerId == GroupMember.me }.reduce(0) { $0 + $1.amountPaise }
    }

    /// My balance: positive = I'm owed, negative = I owe.
    static func myBalance(_ bills: [GroupBill]) -> Int { balances(bills)[GroupMember.me] ?? 0 }

    /// My share per group category, largest first.
    static func myShareByCategory(_ bills: [GroupBill]) -> [(categoryId: String, paise: Int)] {
        var out: [String: Int] = [:]
        for b in bills where !b.isSettlement && b.myShare > 0 { out[b.categoryId, default: 0] += b.myShare }
        return out.map { ($0.key, $0.value) }.sorted { $0.paise > $1.paise }
    }

    /// Pays everyone back with as few payments as possible: largest debtor
    /// pays largest creditor until all balances are zero.
    static func settlements(_ balances: [String: Int]) -> [(from: String, to: String, paise: Int)] {
        var owe = balances.filter { $0.value < 0 }.map { ($0.key, -$0.value) }.sorted { $0.1 > $1.1 }
        var get = balances.filter { $0.value > 0 }.map { ($0.key, $0.value) }.sorted { $0.1 > $1.1 }
        var out: [(String, String, Int)] = []
        var i = 0, j = 0
        while i < owe.count, j < get.count {
            let p = min(owe[i].1, get[j].1)
            if p > 0 { out.append((owe[i].0, get[j].0, p)) }
            owe[i].1 -= p
            get[j].1 -= p
            if owe[i].1 == 0 { i += 1 }
            if get[j].1 == 0 { j += 1 }
        }
        return out
    }

    /// Splits `total` paise equally between `members`; the first few take the leftover paise.
    static func equalShares(_ total: Int, members: [String]) -> [String: Int] {
        guard !members.isEmpty else { return [:] }
        let base = total / members.count
        var left = total - base * members.count
        var out: [String: Int] = [:]
        for m in members {
            out[m] = base + (left > 0 ? 1 : 0)
            if left > 0 { left -= 1 }
        }
        return out
    }

    /// Splits `total` by weights (shares like 2 : 1 : 1); rounding goes to the first members.
    static func weightedShares(_ total: Int, weights: [String: Int], order: [String]) -> [String: Int] {
        let members = order.filter { (weights[$0] ?? 0) > 0 }
        let sum = members.reduce(0) { $0 + (weights[$1] ?? 0) }
        guard sum > 0 else { return [:] }
        var out: [String: Int] = [:]
        for m in members { out[m] = total * (weights[m] ?? 0) / sum }
        var left = total - out.values.reduce(0, +)
        for m in members where left > 0 {
            out[m, default: 0] += 1
            left -= 1
        }
        return out
    }
}
