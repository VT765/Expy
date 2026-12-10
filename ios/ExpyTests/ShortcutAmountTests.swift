import Testing
@testable import Expy

/// Amounts typed or spoken into the Log Transaction shortcut.
struct ShortcutAmountTests {
    @Test func readsPlainAndFormattedAmounts() {
        #expect(ShortcutAmount.value("250") == 250)
        #expect(ShortcutAmount.value("₹1,200") == 1200)
        #expect(ShortcutAmount.value("Rs 99.5") == 99.5)
    }

    @Test func worksOutSums() {
        #expect(ShortcutAmount.value("250+120") == 370)
        #expect(ShortcutAmount.value("1200/3") == 400)
        #expect(ShortcutAmount.value("500 - 10%") == 450)
        #expect(ShortcutAmount.value("2 x 150") == 300)
    }

    @Test func rejectsNothingOrZero() {
        #expect(ShortcutAmount.value("") == nil)
        #expect(ShortcutAmount.value("abc") == nil)
        #expect(ShortcutAmount.value("0") == nil)
    }
}
