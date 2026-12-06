import Foundation
import Testing
@testable import Expy

/// Borrowing from someone (you owe them) and splitting one bill between
/// several people.
@MainActor
struct BorrowAndGroupSplitTests {
    private let range = DateRange(start: TestData.date(2026, 11, 1, 0), end: TestData.date(2026, 12, 1, 0), label: "Nov")
    private let now = TestData.date(2026, 11, 28)

    private func personMoney(_ amount: Double, kind: TransactionKind, category: String, person: String, day: Int = 12) -> Entry {
        let e = TestData.entry(amount, kind: kind, category: category, date: TestData.date(2026, 11, day), account: "acc_hdfc")
        e.settlement = true
        e.personId = person
        return e
    }

    private func part(_ amount: Double, for person: String?, split: String, created: Int) -> Entry {
        let e = TestData.entry(amount, category: "cat_food", note: "Zomato", date: TestData.date(2026, 11, 10), account: "acc_hdfc")
        e.forOthers = person != nil
        e.personId = person
        e.splitId = split
        e.createdAt = TestData.date(2026, 11, 10).addingTimeInterval(Double(created))
        return e
    }

    // MARK: Borrowed money

    @Test func borrowingMeansYouOweThem() {
        let borrowed = personMoney(1_000, kind: .credit, category: Defaults.borrowedCategoryId, person: "per_priya")
        let paidBack = personMoney(400, kind: .expense, category: Defaults.borrowedCategoryId, person: "per_priya", day: 20)
        #expect(borrowed.isBorrowed && !borrowed.isSettlement && !borrowed.isIncome)
        #expect(paidBack.isPayingBack && !paidBack.isLent && !paidBack.isMySpending)
        let entries = [borrowed, paidBack]
        #expect(PeopleLedger.owed(by: "per_priya", in: entries) == -600)
        let priya = Person(id: "per_priya", name: "Priya", order: 0)
        #expect(PeopleLedger.totalYouOwe(entries, people: [priya]) == 600)
        #expect(PeopleLedger.totalOwed(entries, people: [priya]) == 0)
        #expect(PeopleLedger.summary(name: "Priya", owed: -600) == "You owe Priya ₹600")
        #expect(PeopleLedger.history(of: "per_priya", in: entries).count == 2)
    }

    @Test func borrowingIsNotIncomeAndPayingBackIsNotSpending() {
        let salary = TestData.entry(5_000, kind: .credit, category: "inc_salary", date: TestData.date(2026, 11, 1), account: "acc_hdfc")
        let borrowed = personMoney(1_000, kind: .credit, category: Defaults.borrowedCategoryId, person: "per_priya")
        let paidBack = personMoney(1_000, kind: .expense, category: Defaults.borrowedCategoryId, person: "per_priya", day: 20)
        let s = Analytics.stats([salary, borrowed, paidBack], range: range, kind: .month, now: now)
        #expect(s.credit == 5_000)
        #expect(s.spent == 0)
        #expect(borrowed.spendPaise == 0 && paidBack.spendPaise == 0)
        // The money still moves through the account.
        let hdfc = Account(id: "acc_hdfc", name: "HDFC", kind: .bank, openingBalancePaise: 0, openingDate: TestData.date(2026, 11, 1), order: 0)
        #expect(DataStore.balance(of: hdfc, entries: [borrowed]) == 1_000)
    }

    @Test func borrowedMoneyIsPersonMoneyBothWays() {
        #expect(Defaults.isPersonMoney(kind: .credit, categoryId: Defaults.borrowedCategoryId))
        #expect(Defaults.isPersonMoney(kind: .expense, categoryId: Defaults.borrowedCategoryId))
        #expect(Defaults.isPersonMoney(kind: .expense, categoryId: Defaults.lentCategoryId))
        #expect(!Defaults.isPersonMoney(kind: .credit, categoryId: "inc_salary"))
        #expect(Defaults.isFallback(Defaults.borrowedCategoryId))
        #expect(PersonRole(kind: .credit, categoryId: Defaults.borrowedCategoryId) == .borrowed)
        #expect(PersonRole(kind: .expense, categoryId: Defaults.borrowedCategoryId) == .paidBack)
        #expect(PersonRole(kind: .expense, categoryId: Defaults.lentCategoryId) == .lent)
        #expect(PersonRole(kind: .expense, categoryId: "cat_food") == nil)
    }

    // MARK: Splitting with several people

    @Test func severalSharesKeepTheRestAsMine() {
        let parts = OthersSplit.split(total: 356.36, shares: [118, 118])
        #expect(parts.mine == 120.36)
        #expect(parts.shares == [118, 118])
        // One share keeps the old rule: empty means all of it.
        #expect(OthersSplit.split(total: 300, shares: [nil]).mine == 0)
        #expect(OthersSplit.equalShare(total: 100, people: 2) == 33.33)
    }

    @Test func severalSharesNeedAmountsPeopleAndRoom() {
        let people: [String?] = ["per_a", "per_b"]
        #expect(OthersSplit.error(total: 300, shares: [100, 100], people: people) == nil)
        #expect(OthersSplit.error(total: 300, shares: [100, nil], people: people) == "Enter each person's share, or tap Equal")
        #expect(OthersSplit.error(total: 300, shares: [100, 0], people: people) == "Each share must be above ₹0")
        #expect(OthersSplit.error(total: 300, shares: [100, 100], people: ["per_a", nil]) == "Pick who each share is for")
        #expect(OthersSplit.error(total: 300, shares: [100, 100], people: ["per_a", "per_a"]) == "Pick a different person for each share")
        #expect(OthersSplit.error(total: 300, shares: [200, 200], people: people) == "Shares add up to more than ₹300")
    }

    @Test func groupSplitIsOneHistoryRow() {
        let mine = part(120.36, for: nil, split: "s1", created: 0)
        let dhaval = part(118, for: "per_dhaval", split: "s1", created: 1)
        let priya = part(118, for: "per_priya", split: "s1", created: 2)
        let splits = HistoryItem.splits(in: [priya, dhaval, mine])
        let rows = HistoryItem.rows([priya, mine, dhaval], splits: splits)
        #expect(rows.count == 1)
        #expect(rows[0].entry.id == mine.id)
        #expect(rows[0].partners.map(\.id) == [dhaval.id, priya.id])
        let names = ["per_dhaval": "Dhaval", "per_priya": "Priya"]
        let line = HistoryView.splitParts(rows[0], names: names)
        #expect(line.map(\.name) == ["You", "Dhaval", "Priya"])
        #expect(line.map(\.amount).reduce(0, +) == 356.36)
        #expect(HistoryView.tag(line) == "Dhaval +1")
        // Each person's share counts towards what they owe.
        let owed = PeopleLedger.owedPaise([mine, dhaval, priya])
        #expect(owed["per_dhaval"] == 11_800 && owed["per_priya"] == 11_800)
    }

    @Test func reviewSuggestionKeepsEveryShare() throws {
        var s = Suggestion(kind: .expense, amount: 470, date: .now, categoryId: "cat_food", note: "Dinner")
        s.forOthers = true
        s.othersAmount = 55
        s.personId = "per_a"
        s.extraShares = [.init(personId: "per_b", amount: 55), .init(personId: "per_c", amount: 55)]
        #expect(s.shares.map(\.personId) == ["per_a", "per_b", "per_c"])
        #expect(OthersSplit.split(total: s.amount, shares: s.shares.map(\.amount)).mine == 305)
        // Saved and loaded again (and older items without extra shares still load).
        let back = try JSONDecoder().decode(Suggestion.self, from: JSONEncoder().encode(s))
        #expect(back.extraShares?.count == 2)
        var old = s
        old.extraShares = nil
        let oldBack = try JSONDecoder().decode(Suggestion.self, from: JSONEncoder().encode(old))
        #expect(oldBack.shares.count == 1)
    }
}
