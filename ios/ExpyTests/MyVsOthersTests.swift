import Foundation
import Testing
@testable import Expy

/// "My spending" never includes money spent on others; that's totalled separately.
@MainActor
struct MyVsOthersTests {
    private let range = DateRange(start: TestData.date(2026, 11, 1, 0), end: TestData.date(2026, 12, 1, 0), label: "Nov")
    private let now = TestData.date(2026, 11, 10)

    private func others(_ amount: Double, _ category: String, note: String = "") -> Entry {
        let e = TestData.entry(amount, category: category, note: note, date: TestData.date(2026, 11, 4))
        e.forOthers = true
        return e
    }

    private var entries: [Entry] {
        [
            TestData.entry(300, category: "cat_food", date: TestData.date(2026, 11, 2)),
            TestData.entry(600, category: "cat_bills", date: TestData.date(2026, 11, 3)),
            others(199, "cat_subscriptions", note: "Recharge bhai"),
            others(1_200, "cat_shopping", note: "Mummy saree"),
            TestData.entry(500, kind: .credit, category: "inc_refund", date: TestData.date(2026, 11, 5)),
        ]
    }

    @Test func statsSplitMySpendingFromOthers() {
        let s = Analytics.stats(entries, range: range, kind: .month, now: now)
        #expect(s.spent == 900)
        #expect(s.othersSpent == 1_399)
        #expect(s.credit == 500)
        #expect(s.categories.map(\.categoryId) == ["cat_bills", "cat_food"])
        #expect(s.othersCategories.map(\.categoryId) == ["cat_shopping", "cat_subscriptions"])
        #expect(s.othersCategories.first?.total == 1_200)
        #expect(s.top.allSatisfy { !$0.forOthers })
    }

    @Test func budgetsAndTrendUseMySpendingOnly() {
        let s = Analytics.stats(entries, range: range, kind: .month, now: now)
        let budget = Budget(id: "budget_total", categoryId: nil, amountPaise: 100_000, updatedAt: now)
        #expect(Analytics.budgets([budget], stats: s, range: range, now: now).total?.spent == 900)
        #expect(Analytics.spent(entries, in: range) == 900)
    }

    @Test func othersDoesNotAffectSectionTotalsOrBalances() {
        let e = others(1_000, "cat_shopping")
        e.accountId = "acc_hdfc"
        #expect(e.spendPaise == 0)
        #expect(e.balanceEffect(on: "acc_hdfc") == -100_000) // still left the account
    }

    @Test func historyFilterAllMeOthers() {
        var f = HistoryFilters()
        let mine = entries[0], theirs = entries[2]
        f.forWhom = .me
        #expect(f.matches(mine, categoryName: "Food") && !f.matches(theirs, categoryName: "Subscriptions"))
        f.forWhom = .others
        #expect(!f.matches(mine, categoryName: "Food") && f.matches(theirs, categoryName: "Subscriptions"))
        f.forWhom = nil
        #expect(f.matches(mine, categoryName: "Food") && f.matches(theirs, categoryName: "Subscriptions"))
    }

    @Test(arguments: [("Recharge bhai", true), ("Mummy ka saree", true), ("dad's medicine", true), ("Didi birthday", true),
                      ("Chai", false), ("Bhaiyaji dhaba", false), ("papad", false)])
    func relationWordsSwitchToOthers(_ note: String, _ expected: Bool) {
        #expect(RelationWords.matches(note) == expected)
    }

    @Test func meTapUndoesTheAutoSwitchAndSaveResets() {
        let m = TapModel()
        m.note = "Recharge bhai"
        m.noteChanged()
        #expect(m.forOthers && m.othersAuto)
        m.setForOthers(false)
        m.note = "Recharge bhai dobara"
        m.noteChanged()
        #expect(!m.forOthers) // a tap wins over the note
    }

    @Test func excelSplitsMySpendingAndOthers() throws {
        let rows = [
            ExportRow(date: TestData.date(2026, 11, 2), time: "9:00 AM", type: "Expense", category: "Food", account: "Cash", note: "Chai",
                      amount: 300, forWhom: "Me"),
            ExportRow(date: TestData.date(2026, 11, 4), time: "9:00 AM", type: "Expense", category: "Shopping", account: "Cash",
                      note: "Mummy saree", amount: 1_200, forWhom: "Others"),
        ]
        let data = try XLSX.workbook(rows: rows, label: "Nov", range: range, categories: ["Food", "Shopping"])
        let tx = try XLSXReader.firstSheet(data)
        #expect(tx[0].last == "For")
        #expect(tx[2].last == "Others")
        #expect(rows.filter(\.isMine).map(\.amount) == [300])
    }
}
