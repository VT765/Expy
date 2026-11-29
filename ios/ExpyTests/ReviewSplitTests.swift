import Foundation
import Testing
@testable import Expy

/// Me | Others in bank-message review: the shared split check, and review
/// items saved before the split fields existed still loading.
struct ReviewSplitTests {
    @Test func othersAmountMustBeAboveZeroAndWithinTheTotal() {
        #expect(OthersSplit.error(total: 214, others: nil) == nil)          // empty = all for others
        #expect(OthersSplit.error(total: 214, others: 107) == nil)
        #expect(OthersSplit.error(total: 214, others: 0) == "Enter an amount above ₹0")
        #expect(OthersSplit.error(total: 214, others: 300) == "Can't be more than ₹214")
    }

    @Test func splitsTheBlinkitOrder() {
        let parts = OthersSplit.split(total: 214, others: 107)
        #expect(parts.mine == 107 && parts.others == 107)
    }

    @Test func olderSavedSuggestionsStillLoad() throws {
        // A review item as saved before forOthers / othersAmount existed.
        let json = """
        {"id":"7B1E1D4C-1B5A-4D0E-9A41-3C1F6E2B8D10","kind":"expense","amount":214,"date":0,
         "categoryId":"cat_groceries","note":"Blinkit","possibleDuplicate":false}
        """
        let s = try JSONDecoder().decode(Suggestion.self, from: Data(json.utf8))
        #expect(s.amount == 214)
        #expect(s.forOthers == nil && !s.isForOthers)
    }

    @Test func creditsAreNeverForOthers() {
        var s = Suggestion(kind: .credit, amount: 500, date: .now, categoryId: "inc_refund", note: "")
        s.forOthers = true
        #expect(!s.isForOthers)
    }
}
