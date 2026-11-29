import Testing
@testable import Expy

/// The note → category guesser: built-in English + Hinglish hints, then learning.
struct CategoryPredictorTests {
    private let debit: Set<String> = ["cat_food", "cat_transport", "cat_shopping", "cat_subscriptions", "cat_bills", "cat_groceries",
                                      "cat_health", "cat_entertainment", "cat_personal_care", "cat_travel", "cat_other"]

    @Test(arguments: [
        ("Panipuri madhuli", "cat_food"), ("pani puri", "cat_food"), ("chai sutta", "cat_food"), ("Zomato dinner", "cat_food"),
        ("swiggy order", "cat_food"), ("vada pav", "cat_food"), ("Maggi at canteen", "cat_food"), ("chicken biryani", "cat_food"),
        ("Uber to office", "cat_transport"), ("ola cab", "cat_transport"), ("petrol bharwaya", "cat_transport"),
        ("auto wala", "cat_transport"), ("metro ride", "cat_transport"),
        ("Jio recharge", "cat_subscriptions"), ("Netflix", "cat_subscriptions"), ("spotify premium", "cat_subscriptions"),
        ("Myntra kurta", "cat_shopping"), ("amazon order", "cat_shopping"), ("Flipkart sale", "cat_shopping"),
        ("haircut", "cat_personal_care"), ("salon visit", "cat_personal_care"),
        ("medical store", "cat_health"), ("doctor fees", "cat_health"), ("dawai for cough", "cat_health"),
        ("sabzi wala", "cat_groceries"), ("doodh", "cat_groceries"), ("Blinkit groceries", "cat_groceries"),
        ("bijli bill", "cat_bills"), ("ghar ka kiraya", "cat_bills"),
        ("PVR movie", "cat_entertainment"), ("Goa flight", "cat_travel"), ("IRCTC ticket", "cat_travel"),
    ])
    func guessesFromBuiltInHints(_ note: String, _ expected: String) {
        let p = CategoryPredictor().predict(note, among: debit)
        #expect(p?.categoryId == expected, "\(note) → \(p?.categoryId ?? "nil")")
    }

    @Test func singleStrongKeywordIsConfidentEnoughToAutoSelect() {
        let p = CategoryPredictor().predict("Swiggy", among: debit)
        #expect(p?.categoryId == "cat_food")
        #expect((p?.confidence ?? 0) >= CategoryPrediction.autoSelect)
    }

    @Test func unknownNotesHaveNoGuess() {
        #expect(CategoryPredictor().predict("xyz qwerty", among: debit) == nil)
        #expect(CategoryPredictor().predict("", among: debit) == nil)
    }

    @Test func onlyCandidatesOfTheEntryKindAreGuessed() {
        let p = CategoryPredictor().predict("Salary November", among: ["inc_salary", "inc_refund", "inc_other"])
        #expect(p?.categoryId == "inc_salary")
    }

    @Test func learnsNewWordsFromHistory() {
        var p = CategoryPredictor()
        for _ in 0..<3 { p.learn(note: "Rahil project print", categoryId: "cat_other") }
        let guess = p.predict("project print", among: debit)
        #expect(guess?.categoryId == "cat_other")
    }

    @Test func exactNoteMatchesAreConfident() {
        var p = CategoryPredictor()
        p.learn(note: "Mess fees", categoryId: "cat_bills")
        p.learn(note: "Mess fees", categoryId: "cat_bills")
        let guess = p.predict("mess fees", among: debit)
        #expect(guess?.categoryId == "cat_bills") // beats the built-in "mess" → Food hint
        #expect((guess?.confidence ?? 0) >= CategoryPrediction.autoSelect)
    }

    @Test func correctionsOutweighHistory() {
        var p = CategoryPredictor()
        p.learn(note: "Chai", categoryId: "cat_food")
        p.learn(note: "Chai", categoryId: "cat_food")
        p.learn(note: "Chai", categoryId: "cat_entertainment", weight: CategoryPredictor.correctionWeight)
        p.learn(note: "Chai", categoryId: "cat_entertainment", weight: CategoryPredictor.correctionWeight)
        #expect(p.predict("chai", among: debit)?.categoryId == "cat_entertainment")
    }

    @Test func tokenizerFoldsPluralsAndJoinsPairs() {
        #expect(NoteTokenizer.tokens("Pani Puri") == ["pani", "puri", "panipuri"])
        #expect(NoteTokenizer.tokens("groceries & bills!") == ["grocery", "bill", "grocerybill"])
        #expect(NoteTokenizer.normalized("  Chai,  2 cups ") == "chai cup")
    }
}
