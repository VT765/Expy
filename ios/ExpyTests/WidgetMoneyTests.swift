import Foundation
import Testing
@testable import Expy

/// The Summary widget's figures: balances per account and the category pie.
@MainActor
struct WidgetMoneyTests {
    private let now = TestData.date(2026, 11, 26, 15)

    private var accounts: [Account] {
        [Account(id: "acc_hdfc", name: "HDFC", kind: .bank, openingBalancePaise: Money.paise(10_000),
                 openingDate: TestData.date(2026, 1, 1), order: 1),
         Account(id: "acc_cash", name: "Cash", kind: .cash, openingBalancePaise: Money.paise(1_000),
                 openingDate: TestData.date(2026, 1, 1), order: 0)]
    }

    @Test func balancesComeFromEveryEntryNotJustTheRecentOnes() {
        let entries = [
            TestData.entry(300, date: TestData.date(2026, 11, 26, 9), account: "acc_cash"),
            TestData.entry(2_000, date: TestData.date(2026, 3, 1), account: "acc_hdfc"),            // months ago
            TestData.entry(5_000, kind: .credit, category: "inc_salary", date: TestData.date(2026, 11, 1), account: "acc_hdfc"),
            TestData.entry(500, kind: .transfer, date: TestData.date(2026, 11, 20), account: "acc_hdfc", to: "acc_cash"),
        ]
        let s = WidgetSnapshotBuilder.build(entries: [], budgets: [], categories: [], cycleDay: 1, usage: [:], lockEnabled: false,
                                            accounts: accounts, allEntries: entries, now: now)
        #expect(s.accounts.map(\.name) == ["Cash", "HDFC"])
        #expect(s.cashInHand == 1_200)
        #expect(s.bankTotal == 12_500)
    }

    @Test func pieHasTheTopFourAndOther() {
        let amounts = [("cat_food", 500.0), ("cat_groceries", 400), ("cat_transport", 300), ("cat_shopping", 200), ("cat_bills", 100), ("cat_health", 50)]
        let entries = amounts.map { TestData.entry($0.1, category: $0.0, date: TestData.date(2026, 11, 10)) }
        let categories = amounts.enumerated().map {
            ExpenseCategory(id: $0.element.0, name: String($0.element.0.dropFirst(4)).capitalized, emoji: "•", colorHex: "#FF6B6B",
                            order: $0.offset, updatedAt: .distantPast)
        }
        let s = WidgetSnapshotBuilder.build(entries: entries, budgets: [], categories: categories, cycleDay: 1, usage: [:], lockEnabled: false, now: now)
        #expect(s.categorySlices.map(\.id) == ["cat_food", "cat_groceries", "cat_transport", "cat_shopping", WidgetSnapshot.otherSliceId])
        #expect(s.categorySlices.last?.amount == 150)
        #expect(s.sliceTotal == 1_550)
        #expect(s.pieDescription.hasPrefix("Spending by category this month: Food ₹500, 32 percent"))
    }

    @Test func noOtherSliceWhenFourOrFewerCategories() {
        let entries = [TestData.entry(500, category: "cat_food", date: TestData.date(2026, 11, 10))]
        let s = WidgetSnapshotBuilder.build(entries: entries, budgets: [], categories: [], cycleDay: 1, usage: [:], lockEnabled: false, now: now)
        #expect(s.categorySlices.map(\.id) == ["cat_food"])
        #expect(s.sliceShare(s.categorySlices[0]) == 1)
    }

    @Test func balanceRowsPutCashFirstAndSumTheRest() {
        var s = WidgetSnapshot()
        s.accounts = [WidgetAccount(id: "a", name: "HDFC", isCash: false, balance: 100),
                      WidgetAccount(id: "b", name: "SBI", isCash: false, balance: 50),
                      WidgetAccount(id: "c", name: "Cash", isCash: true, balance: 10),
                      WidgetAccount(id: "d", name: "ICICI", isCash: false, balance: 5)]
        #expect(s.balanceRows(limit: 4).map(\.name) == ["Cash", "HDFC", "SBI", "ICICI"])
        let rows = s.balanceRows(limit: 3)
        #expect(rows.map(\.name) == ["Cash", "HDFC", "+2 more"])
        #expect(rows.last?.balance == 55)
    }

    @Test func emptyStates() {
        let s = WidgetSnapshot()
        #expect(s.cashInHand == nil)
        #expect(s.bankTotal == nil)
        #expect(s.balanceRows(limit: 3).isEmpty)
        #expect(s.pieDescription == "No spending yet this month")
    }
}
