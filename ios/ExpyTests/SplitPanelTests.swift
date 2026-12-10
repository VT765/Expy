import Testing
@testable import Expy

/// Home's split panel: Custom shares, including my own, set the amount.
@MainActor
struct SplitPanelTests {
    private func model(people: [String]) -> TapModel {
        let m = TapModel()
        m.setForOthers(true)
        for p in people { m.toggleSplitPerson(p) }
        return m
    }

    private func type(_ m: TapModel, _ digits: String) {
        for c in digits { m.pressCalc(String(c)) }
    }

    @Test func customSharesAddUpToTheAmount() {
        let m = model(people: ["vansh", "rahil"])
        m.setSplitMode(.custom)
        m.editShare(0); type(m, "600")
        m.editShare(1); type(m, "50")
        m.editShare(-1); type(m, "20")
        #expect(m.value == 670)
        #expect(m.mineShare == "20")
        #expect(m.othersAmountError == nil)
    }

    @Test func customStartsFromTheEqualSplit() {
        let m = model(people: ["vansh", "rahil"])
        type(m, "300")
        m.setSplitMode(.equal)
        m.setSplitMode(.custom)
        #expect(m.othersAmount == "100")
        #expect(m.mineShare == "100")
        m.editShare(-1); type(m, "40")
        #expect(m.value == 240)
    }
}
