import Testing
@testable import Expy

@MainActor
struct GroupMathTests {
    private func bill(_ paise: Int, payer: String, _ shares: [String: Int], settle: Bool = false) -> GroupBill {
        GroupBill(groupId: "g", amountPaise: paise, note: "", categoryId: "gc_food", date: .now, payerId: payer, shares: shares, isSettlement: settle)
    }

    @Test func equalSharesSpreadLeftoverPaise() {
        #expect(GroupMath.equalShares(1000, members: ["me", "a", "b"]) == ["me": 334, "a": 333, "b": 333])
    }

    @Test func weightedSharesFollowWeights() {
        #expect(GroupMath.weightedShares(1200, weights: ["me": 2, "a": 1, "b": 1], order: ["me", "a", "b"]) == ["me": 600, "a": 300, "b": 300])
    }

    @Test func balancesAndSettling() {
        // I pay 900 for three; Rahul pays 300 for me and him.
        let bills = [bill(900, payer: "me", ["me": 300, "a": 300, "b": 300]), bill(300, payer: "a", ["me": 150, "a": 150])]
        let bal = GroupMath.balances(bills)
        #expect(bal == ["me": 450, "a": -150, "b": -300])
        #expect(GroupMath.myShare(bills) == 450)
        #expect(GroupMath.total(bills) == 1200)
        let pays = GroupMath.settlements(bal)
        #expect(pays.count == 2)
        #expect(pays.allSatisfy { $0.to == "me" })
        // Recording both payments clears everyone.
        let settled = bills + pays.map { bill($0.paise, payer: $0.from, [$0.to: $0.paise], settle: true) }
        #expect(GroupMath.balances(settled).values.allSatisfy { $0 == 0 })
        #expect(GroupMath.total(settled) == 1200)
    }
}
