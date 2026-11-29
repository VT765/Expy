import Foundation
import Testing
@testable import Expy

/// "Convert to Others": entries move, become Others, keep the name in the note; undo restores everything.
@MainActor
struct CategoryConverterTests {
    @Test func convertsAndUndoesExactly() {
        let brother = ExpenseCategory(id: "cat_brother", name: "Brother", emoji: "👦", colorHex: "#5AC8FA", order: 11, updatedAt: .distantPast)
        let recharge = TestData.entry(199, category: "cat_brother", note: "Recharge", date: TestData.date(2026, 11, 3))
        let blank = TestData.entry(500, category: "cat_brother", note: "", date: TestData.date(2026, 11, 4))
        let deleted = TestData.entry(50, category: "cat_brother", note: "old", date: TestData.date(2026, 11, 5))
        deleted.deletedAt = .now
        let food = TestData.entry(80, category: "cat_food", note: "Chai", date: TestData.date(2026, 11, 5))
        let rule = RecurringRule(kind: .expense, amountPaise: 19_900, categoryId: "cat_brother", accountId: nil, note: "Recharge",
                                 frequency: .monthly, startDate: TestData.date(2026, 12, 1))
        let budget = Budget(id: "budget_cat_brother", categoryId: "cat_brother", amountPaise: 100_000, updatedAt: .distantPast)
        let all = [recharge, blank, deleted, food]

        #expect(CategoryConverter.affected(brother, in: all).count == 2) // the preview count
        let c = CategoryConverter.convert(brother, to: Defaults.otherCategoryId, entries: all, rules: [rule], budget: budget)

        #expect(recharge.note == "Recharge · Brother" && recharge.forOthers && recharge.categoryId == "cat_other")
        #expect(blank.note == "Brother" && blank.forOthers)
        #expect(deleted.categoryId == "cat_brother" && !deleted.forOthers) // deleted entries untouched
        #expect(food.categoryId == "cat_food" && !food.forOthers)
        #expect(rule.categoryId == "cat_other")
        #expect(brother.deletedAt != nil && budget.deletedAt != nil)
        #expect(c.entries.count == 2)

        CategoryConverter.undo(c, category: brother, entries: all, rules: [rule], budget: budget)
        #expect(recharge.note == "Recharge" && !recharge.forOthers && recharge.categoryId == "cat_brother")
        #expect(blank.note == "" && blank.categoryId == "cat_brother")
        #expect(rule.categoryId == "cat_brother")
        #expect(brother.deletedAt == nil && budget.deletedAt == nil)
    }

    @Test func conversionRecordSurvivesBeingSaved() throws {
        let c = CategoryConversion(categoryId: "cat_brother", categoryName: "Brother", replacementId: "cat_other",
                                   entries: [.init(id: "tx_1", categoryId: "cat_brother", note: "Recharge", forOthers: false)],
                                   ruleIds: [], budgetWasActive: false, date: TestData.date(2026, 11, 24))
        let again = try JSONDecoder().decode(CategoryConversion.self, from: JSONEncoder().encode(c))
        #expect(again == c)
    }
}
