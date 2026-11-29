import Testing
@testable import Expy

/// The amount-for-others field on Tap: validation, clearing, and the split.
@MainActor
struct OthersAmountTests {
    @Test func emptyMeansAllForOthers() {
        let parts = TapModel.split(total: 500, others: nil)
        #expect(parts.mine == 0 && parts.others == 500)
    }

    @Test func splitIsExactInPaise() {
        let parts = TapModel.split(total: 1000.10, others: 333.33)
        #expect(parts.others == 333.33)
        #expect(parts.mine == 666.77)
    }

    @Test func mustBeAboveZeroAndNoMoreThanTheAmount() {
        let m = TapModel()
        m.amount = "500"
        m.setForOthers(true)
        #expect(m.othersAmountError == nil)
        m.othersAmount = "0"
        #expect(m.othersAmountError != nil)
        #expect(!m.canSave(from: nil, to: nil))
        m.othersAmount = "600"
        #expect(m.othersAmountError != nil)
        m.othersAmount = "200"
        #expect(m.othersAmountError == nil)
        #expect(m.canSave(from: nil, to: nil))
    }

    @Test func switchingBackToMeClearsIt() {
        let m = TapModel()
        m.amount = "500"
        m.setForOthers(true)
        m.othersAmount = "200"
        m.setForOthers(false)
        #expect(m.othersAmount.isEmpty)
        #expect(!m.showsOthersAmount)
    }

    @Test func onlyDebitsShowIt() {
        let m = TapModel()
        m.setForOthers(true)
        m.othersAmount = "50"
        m.kind = .credit
        m.kindChanged()
        #expect(!m.showsOthersAmount)
        #expect(m.othersAmount.isEmpty)
    }

    @Test func pastedTextIsCleaned() {
        let m = TapModel()
        m.othersAmount = "₹1,200.505"
        m.othersAmountEdited()
        #expect(m.othersAmount == "1200.50")
    }
}
