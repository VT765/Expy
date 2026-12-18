import XCTest

/// Drives real swipes in the simulator: pages change on a horizontal swipe,
/// but not when the swipe starts on a chip row that scrolls sideways.
final class PageSwipeUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUp() {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-startTab", "1", "-noSplash"]
        app.launch()
    }

    private var tapPage: XCUIElement { app.staticTexts["How much?"] }
    private var historyPage: XCUIElement { app.buttons["Search"] }

    private func openHistory() { app.tabBars.buttons["History"].tap() }

    func testSwipeLeftAndRightChangesPage() {
        XCTAssertTrue(tapPage.waitForExistence(timeout: 5))
        swipe(from: 0.85, to: 0.15)
        // The selected tab changes at once; Insights can take a moment to draw in a debug build.
        XCTAssertTrue(app.tabBars.buttons["Insights"].waitForSelection(timeout: 3), "swipe left from Home should select Insights")
        XCTAssertTrue(app.staticTexts["Avg / day"].waitForExistence(timeout: 10), "Analytics should appear")
        XCTAssertFalse(tapPage.exists)
        swipe(from: 0.15, to: 0.85)
        XCTAssertTrue(tapPage.waitForExistence(timeout: 3), "swipe right should return to Tap")
        swipe(from: 0.15, to: 0.85)
        XCTAssertTrue(historyPage.waitForExistence(timeout: 3), "swipe right from Home should open History")
    }

    /// Types on the in-app number pad, one key at a time.
    private func typeOnPad(_ keys: String) {
        for k in keys {
            let key = app.buttons[k == "." ? "Decimal point" : String(k)].firstMatch
            XCTAssertTrue(key.waitForExistence(timeout: 3), "the number pad should show key \(k)")
            key.tap()
        }
    }

    /// "Spent today ₹…" under "How much?".
    private var todayLine: XCUIElement { app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Spent today'")).firstMatch }

    /// A realistic thumb swipe across the top of the page (titles and the amount; rows and chip strips keep their own swipes).
    private func swipe(from: Double, to: Double) {
        let start = app.coordinate(withNormalizedOffset: CGVector(dx: from, dy: 0.1))
        let end = app.coordinate(withNormalizedOffset: CGVector(dx: to, dy: 0.1))
        start.press(forDuration: 0.05, thenDragTo: end, withVelocity: .fast, thenHoldForDuration: 0)
    }

    func testChipRowScrollsInsteadOfChangingPage() {
        XCTAssertTrue(tapPage.waitForExistence(timeout: 5))
        // Whichever category chip is on screen (the row scrolls to the last-used category).
        let chip = ["Food", "Transport", "Shopping", "Subscriptions", "Bills", "Groceries", "Health", "Travel", "Other"]
            .lazy.map { self.app.buttons[$0].firstMatch }
            .first { $0.exists && self.app.frame.contains($0.frame) }
        XCTAssertNotNil(chip, "a category chip should be visible")
        chip?.swipeLeft()
        XCTAssertTrue(tapPage.exists, "swiping the category chips must not leave the Tap page")
    }

    /// With "Swipe between tabs" off (set for this launch only), a swipe stays on the page.
    func testSwipeOffKeepsThePage() {
        app.terminate()
        app.launchArguments += ["-swipeBetweenTabs", "NO"]
        app.launch()
        XCTAssertTrue(tapPage.waitForExistence(timeout: 5))
        swipe(from: 0.85, to: 0.15)
        XCTAssertTrue(app.tabBars.buttons["Home"].isSelected, "with swiping off the tab must not change")
        XCTAssertTrue(tapPage.exists)
    }

    /// Tapping a category in Insights › Overview opens Insights › History filtered to it.
    func testAnalyticsCategoryOpensHistory() {
        XCTAssertTrue(tapPage.waitForExistence(timeout: 5))
        app.tabBars.buttons["Insights"].tap()
        let row = app.buttons.matching(NSPredicate(format: "label CONTAINS 'of spending'")).firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 10), "Analytics lists categories")
        row.tap()
        XCTAssertTrue(app.tabBars.buttons["History"].waitForSelection(timeout: 3), "a category opens History")
        XCTAssertTrue(historyPage.waitForExistence(timeout: 3))
    }

    func testTabBarStillWorks() {
        XCTAssertTrue(tapPage.waitForExistence(timeout: 5))
        app.tabBars.buttons["Profile"].tap()
        app.buttons["Settings"].firstMatch.tap()
        XCTAssertTrue(app.staticTexts["Quick Launch setup"].waitForExistence(timeout: 3))
    }

    func testCreditShowsCreditCategories() {
        XCTAssertTrue(tapPage.waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Food"].firstMatch.exists)
        app.buttons["Credit"].tap()
        XCTAssertTrue(app.buttons["Salary"].firstMatch.waitForExistence(timeout: 3), "Credit should show credit categories")
        XCTAssertFalse(app.buttons["Food"].firstMatch.exists)
    }

    func testTypingTheAmountOnThePad() {
        XCTAssertTrue(tapPage.waitForExistence(timeout: 5))
        typeOnPad("250")
        XCTAssertTrue(app.buttons["Amount ₹250"].waitForExistence(timeout: 3), "pad digits should show as ₹250")
        typeOnPad(".509")
        XCTAssertTrue(app.buttons["Amount ₹250.50"].waitForExistence(timeout: 3), "only two decimals are kept (.509 → .50)")
        // 250.50 → 250.5 → 250. → 250 (the label always shows two decimals, so check after three).
        for _ in 0..<3 { app.buttons["Delete"].tap() }
        XCTAssertTrue(app.buttons["Amount ₹250"].waitForExistence(timeout: 3), "delete removes the last digit")
        XCTAssertFalse(app.keyboards.firstMatch.exists, "the amount never opens the system keyboard")
    }

    /// Save shows "₹5 · Category" with Undo, and Undo takes the entry back.
    func testSaveShowsUndoToast() {
        XCTAssertTrue(todayLine.waitForExistence(timeout: 5))
        let before = todayLine.label
        typeOnPad("5")
        app.buttons["Save"].tap()
        let undo = app.buttons["Undo"]
        XCTAssertTrue(undo.waitForExistence(timeout: 3), "saving shows a toast with Undo")
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH '₹5 · '")).firstMatch.exists,
                      "the toast reads ₹5 · category")
        undo.tap()
        let restored = NSPredicate(format: "label == %@", before)
        XCTAssertEqual(XCTWaiter().wait(for: [XCTNSPredicateExpectation(predicate: restored, object: todayLine)], timeout: 3), .completed,
                       "Undo takes the ₹5 back out of today's total")
    }

    /// A swipe that starts on a button changes page and must not press the button.
    func testSwipeStartingOnButtonsDoesNotPressThem() {
        XCTAssertTrue(tapPage.waitForExistence(timeout: 5))
        let pickDate = app.buttons["Pick date"]
        XCTAssertTrue(pickDate.waitForExistence(timeout: 3))
        let start = pickDate.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        start.press(forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.05, dy: 0.3)),
                    withVelocity: .fast, thenHoldForDuration: 0)
        XCTAssertTrue(app.tabBars.buttons["Insights"].waitForSelection(timeout: 3), "the swipe should change page")
        XCTAssertFalse(app.datePickers.firstMatch.exists, "Pick date must not open from a swipe")

    }

    /// The first entry in History (entries live there now that Home has no recent list).
    private var firstHistoryRow: XCUIElement {
        openHistory()
        return app.collectionViews.firstMatch.buttons.firstMatch
    }

    /// Tapping a transaction opens the detail card; tapping outside closes it.
    func testTapShowsDetailCardAndOutsideCloses() throws {
        XCTAssertTrue(tapPage.waitForExistence(timeout: 5))
        let row = firstHistoryRow
        guard row.waitForExistence(timeout: 3) else { throw XCTSkip("no entries in this simulator") }
        row.tap()
        XCTAssertTrue(app.staticTexts["Type"].waitForExistence(timeout: 3), "the detail card should open")
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.9)).tap()
        XCTAssertTrue(app.staticTexts["Type"].waitForNonExistence(timeout: 3), "tapping outside should close it")
    }

    /// Swiping a transaction right edits it, left deletes it, and neither changes page.
    func testRowSwipeRightEditsAndLeftDeletes() throws {
        XCTAssertTrue(tapPage.waitForExistence(timeout: 5))
        let row = firstHistoryRow
        guard row.waitForExistence(timeout: 3) else { throw XCTSkip("no entries in this simulator") }
        row.swipeRight()
        // A quick swipe may only reveal the action instead of completing it.
        if !app.staticTexts["Edit entry"].waitForExistence(timeout: 1), app.buttons["Edit"].exists { app.buttons["Edit"].tap() }
        XCTAssertTrue(app.staticTexts["Edit entry"].waitForExistence(timeout: 3), "swipe right should open the edit card")
        XCTAssertTrue(app.tabBars.buttons["History"].isSelected, "a row swipe must not change page")
        app.buttons["Cancel"].tap()
        XCTAssertTrue(app.staticTexts["Edit entry"].waitForNonExistence(timeout: 3))

        row.swipeLeft()
        if !app.staticTexts["Entry deleted"].waitForExistence(timeout: 1), app.buttons["Delete"].exists { app.buttons["Delete"].tap() }
        XCTAssertTrue(app.staticTexts["Entry deleted"].waitForExistence(timeout: 3), "swipe left should delete")
        XCTAssertTrue(app.tabBars.buttons["History"].isSelected, "a row swipe must not change page")
        app.buttons["Undo"].tap()
    }

    /// History still scrolls vertically, and its rows swipe to edit without changing page.
    func testHistoryScrollsAndRowsSwipe() throws {
        XCTAssertTrue(tapPage.waitForExistence(timeout: 5))
        openHistory()
        let list = app.collectionViews.firstMatch
        guard list.waitForExistence(timeout: 3), list.cells.count > 3 else { throw XCTSkip("not enough history in this simulator") }
        // Swipe a fully visible entry first (not a day/category header cell).
        let row = list.buttons.firstMatch
        row.swipeRight()
        XCTAssertTrue(app.staticTexts["Edit entry"].waitForExistence(timeout: 3), "swipe right on a History row edits it")
        XCTAssertTrue(app.tabBars.buttons["History"].isSelected, "and stays on History")
        app.buttons["Cancel"].tap()
        XCTAssertTrue(app.staticTexts["Edit entry"].waitForNonExistence(timeout: 3))

        // Compare which entry is on top: cells are reused, so their frames don't tell.
        let topBefore = list.buttons.firstMatch.label
        list.swipeUp()
        list.swipeUp()
        XCTAssertNotEqual(list.buttons.firstMatch.label, topBefore, "History should scroll vertically")
    }

    /// The number pad sits above Save, and Save above the tab bar.
    func testPadAndSaveStayAboveTheTabBar() {
        XCTAssertTrue(tapPage.waitForExistence(timeout: 5))
        typeOnPad("250")
        let save = app.buttons["Save"]
        let zero = app.buttons["0"].firstMatch
        XCTAssertTrue(save.waitForExistence(timeout: 3))
        XCTAssertLessThanOrEqual(zero.frame.maxY, save.frame.minY + 1, "the pad must not cover Save")
        XCTAssertLessThanOrEqual(save.frame.maxY, app.tabBars.firstMatch.frame.minY + 1, "Save must not be under the tab bar")
        XCTAssertTrue(save.isHittable)
        XCTAssertTrue(zero.isHittable)
    }

    /// "Today: ₹X" opens the insights drawer (the pad leaves no room for the
    /// swipe-up peek on this phone); a tap outside closes it; the form behind
    /// still works when it's collapsed.
    func testInsightsDrawerOpensAndCloses() {
        XCTAssertTrue(todayLine.waitForExistence(timeout: 5), "Home shows today's total")
        todayLine.tap()
        let title = app.staticTexts["Insights"]
        XCTAssertTrue(title.waitForExistence(timeout: 3), "tapping today's total opens the drawer")
        XCTAssertTrue(app.tabBars.buttons["Home"].isSelected, "a vertical swipe must not change page")
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.1)).tap()
        XCTAssertTrue(title.waitForNonExistence(timeout: 3), "a tap outside collapses it")
        // Collapsed, the controls above it still respond.
        app.buttons["Credit"].tap()
        XCTAssertTrue(app.staticTexts["How much came in?"].waitForExistence(timeout: 2))
    }

    /// Half open, the widgets swipe sideways like a Smart Stack (dots follow)
    /// instead of changing the app's page.
    func testHalfOpenCarouselSwipesBetweenCards() {
        app.terminate()
        app.launchArguments += ["-demoDrawer", "half"]
        app.launch()
        let dots = app.otherElements["Insights page"]
        XCTAssertTrue(dots.waitForExistence(timeout: 5))
        XCTAssertTrue((dots.value as? String)?.hasPrefix("1 of 4") == true)
        // Drag right-to-left across the card just above the dots.
        let card = dots.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0)).withOffset(CGVector(dx: 0, dy: -90))
        let start = card.withOffset(CGVector(dx: 140, dy: 0))
        start.press(forDuration: 0.05, thenDragTo: card.withOffset(CGVector(dx: -140, dy: 0)), withVelocity: .fast, thenHoldForDuration: 0)
        let second = NSPredicate(format: "value BEGINSWITH '2 of 4'")
        XCTAssertEqual(XCTWaiter().wait(for: [XCTNSPredicateExpectation(predicate: second, object: dots)], timeout: 3), .completed,
                       "a sideways swipe on a card moves to the next card")
        XCTAssertTrue(app.tabBars.buttons["Home"].isSelected, "and doesn't change page")
    }
}

private extension XCUIElement {
    func waitForNonExistence(timeout: TimeInterval) -> Bool {
        let gone = NSPredicate(format: "exists == false")
        return XCTWaiter().wait(for: [XCTNSPredicateExpectation(predicate: gone, object: self)], timeout: timeout) == .completed
    }

    func waitForSelection(timeout: TimeInterval) -> Bool {
        let selected = NSPredicate(format: "isSelected == true")
        return XCTWaiter().wait(for: [XCTNSPredicateExpectation(predicate: selected, object: self)], timeout: timeout) == .completed
    }
}
