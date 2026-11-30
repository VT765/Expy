import Foundation
import SwiftData
import Testing
@testable import Expy

/// Splitting with people: what they owe, repayments that aren't income,
/// and old stores and backups that load without people.
@MainActor
struct PeopleTests {
    private let range = DateRange(start: TestData.date(2026, 11, 1, 0), end: TestData.date(2026, 12, 1, 0), label: "Nov")
    private let now = TestData.date(2026, 11, 28)

    private func share(_ amount: Double, for person: String?, day: Int = 10) -> Entry {
        let e = TestData.entry(amount, category: "cat_groceries", note: "Blinkit", date: TestData.date(2026, 11, day), account: "acc_hdfc")
        e.forOthers = true
        e.personId = person
        return e
    }

    private func repayment(_ amount: Double, from person: String, day: Int = 20) -> Entry {
        let e = TestData.entry(amount, kind: .credit, category: Defaults.otherCreditCategoryId, date: TestData.date(2026, 11, day),
                               account: "acc_hdfc")
        e.settlement = true
        e.personId = person
        return e
    }

    @Test func owedIsSharesMinusRepayments() {
        let deleted = share(500, for: "per_rahul")
        deleted.deletedAt = now
        let entries = [share(107, for: "per_rahul"), share(533, for: "per_rahul"), repayment(200, from: "per_rahul"),
                       share(90, for: "per_amit"), share(1_000, for: nil), deleted]
        let owed = PeopleLedger.owedPaise(entries)
        #expect(owed["per_rahul"] == 44_000)
        #expect(owed["per_amit"] == 9_000)
        #expect(owed.count == 2) // unassigned "Others" isn't anyone's debt
        #expect(PeopleLedger.history(of: "per_rahul", in: entries).count == 3)
    }

    @Test func totalOwedIgnoresOverpaymentsAndDeletedPeople() {
        let rahul = Person(id: "per_rahul", name: "Rahul", order: 0)
        let amit = Person(id: "per_amit", name: "Amit", order: 1)
        let entries = [share(300, for: "per_rahul"), share(100, for: "per_amit"), repayment(150, from: "per_amit"),
                       share(999, for: "per_gone")]
        #expect(PeopleLedger.totalOwed(entries, people: [rahul, amit]) == 300)
        #expect(PeopleLedger.summary(name: "Amit", owed: -50) == "You owe Amit ₹50")
        #expect(PeopleLedger.summary(name: "Rahul", owed: 0) == "All square with Rahul")
    }

    @Test func repaymentsAreNotIncomeOrSpending() {
        let salary = TestData.entry(5_000, kind: .credit, category: "inc_salary", date: TestData.date(2026, 11, 1), account: "acc_hdfc")
        let mine = TestData.entry(107, category: "cat_groceries", date: TestData.date(2026, 11, 10), account: "acc_hdfc")
        let back = repayment(107, from: "per_rahul")
        let s = Analytics.stats([salary, mine, share(107, for: "per_rahul"), back], range: range, kind: .month, now: now)
        #expect(s.credit == 5_000)
        #expect(s.spent == 107)
        #expect(s.othersSpent == 107)
        #expect(back.spendPaise == 0)
        #expect(back.isSettlement && !back.isIncome)
        // The money still lands in the account.
        #expect(back.balanceEffect(on: "acc_hdfc") == 10_700)
    }

    @Test func entryFieldsRoundTripAndOldBackupsLoad() throws {
        let e = share(107, for: "per_rahul")
        e.splitId = "split_1"
        var dto = EntryDTO(e)
        let again = try JSONDecoder().decode(EntryDTO.self, from: JSONEncoder().encode(dto))
        #expect(again.personId == "per_rahul" && again.splitId == "split_1" && !again.settlement)
        dto = EntryDTO(repayment(50, from: "per_rahul"))
        #expect(try JSONDecoder().decode(EntryDTO.self, from: JSONEncoder().encode(dto)).settlement)

        let old = """
        {"app":"expy","version":2,"exportedAt":0,"categories":[],"budgets":[],
         "transactions":[{"id":"tx_1","type":"credit","amountPaise":500,"categoryId":"inc_other","note":"","date":0}]}
        """
        let b = try JSONDecoder().decode(BackupFile.self, from: Data(old.utf8))
        #expect(b.people == nil)
        #expect(b.transactions[0].personId == nil && !b.transactions[0].settlement)
        var withPeople = b
        withPeople.people = [PersonDTO(Person(id: "per_rahul", name: "Rahul", order: 0))]
        let decoded = try JSONDecoder().decode(BackupFile.self, from: JSONEncoder().encode(withPeople))
        #expect(decoded.people?.first?.name == "Rahul")
    }

    @Test func exportNamesThePersonAndKeepsRepaymentsOutOfCredits() {
        let share = ExportRow(date: now, time: "9:00 AM", type: "Expense", category: "Groceries", account: "HDFC", note: "Blinkit",
                              amount: 107, forWhom: "Others · Rahul")
        let me = ExportRow(date: now, time: "9:00 AM", type: "Expense", category: "Groceries", account: "HDFC", note: "Blinkit",
                           amount: 107, forWhom: "Me")
        #expect(share.isForOthers && !share.isMine)
        #expect(me.isMine && !me.isForOthers)
    }

    private func loan(_ amount: Double, to person: String) -> Entry {
        let e = TestData.entry(amount, category: Defaults.lentCategoryId, date: TestData.date(2026, 11, 12), account: "acc_hdfc")
        e.settlement = true
        e.personId = person
        return e
    }

    @Test func loansAddToWhatTheyOweButAreNotSpending() {
        let lent = loan(2_000, to: "per_priya")
        let entries = [lent, share(118, for: "per_priya"), repayment(500, from: "per_priya")]
        #expect(PeopleLedger.owedPaise(entries)["per_priya"] == 161_800)
        #expect(lent.isLent && !lent.isMySpending && !lent.isForOthers)
        #expect(lent.spendPaise == 0)
        #expect(lent.balanceEffect(on: "acc_hdfc") == -200_000)
        let s = Analytics.stats(entries, range: range, kind: .month, now: now)
        #expect(s.spent == 0 && s.othersSpent == 118 && s.credit == 0)
        #expect(PeopleLedger.history(of: "per_priya", in: entries).count == 3)
    }

    @Test func aSplitShowsAsOneRowEvenWhenFiltered() {
        let mine = TestData.entry(238.36, note: "Zomato", date: TestData.date(2026, 11, 30))
        mine.splitId = "split_1"
        let theirs = share(118, for: "per_dhaval", day: 30)
        theirs.splitId = "split_1"
        let solo = TestData.entry(50, category: "cat_transport", date: TestData.date(2026, 11, 30))
        let splits = HistoryItem.splits(in: [theirs, mine, solo])
        let rows = HistoryItem.rows([theirs, solo, mine], splits: splits)
        #expect(rows.count == 2)
        #expect(rows[0].entry.id == mine.id && rows[0].partner?.id == theirs.id)
        // Filtered to Others, only their half matches, but the row is still the whole split.
        let filtered = HistoryItem.rows([theirs], splits: splits)
        #expect(filtered.count == 1 && filtered[0].partner?.amount == 118)
        // A deleted half leaves a plain row.
        theirs.deletedAt = now
        #expect(HistoryItem.rows([mine], splits: HistoryItem.splits(in: [mine, theirs]))[0].partner == nil)
    }

    @Test func v5StoreOpensWithNoPeople() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("v5-\(UUID().uuidString).store")
        do {
            let schema = Schema(versionedSchema: SchemaV5.self)
            let container = try ModelContainer(for: schema, configurations: ModelConfiguration(schema: schema, url: url))
            let ctx = container.mainContext
            let day = TestData.date(2026, 11, 20)
            let e = SchemaV5.Entry(id: "tx_1", kindRaw: "credit", amountPaise: 10_700, categoryId: "inc_other",
                                   note: "Rahul", date: day, createdAt: day, updatedAt: day)
            ctx.insert(e)
            let others = SchemaV5.Entry(id: "tx_2", kindRaw: "expense", amountPaise: 10_700, categoryId: "cat_food",
                                        note: "Blinkit", date: day, createdAt: day, updatedAt: day)
            others.forOthers = true
            ctx.insert(others)
            try ctx.save()
        }
        let container = try ModelContainer(for: Persistence.schema, migrationPlan: ExpyMigrationPlan.self,
                                           configurations: ModelConfiguration(schema: Persistence.schema, url: url))
        let ctx = container.mainContext
        let entries = try ctx.fetch(FetchDescriptor<Entry>())
        let credit = try #require(entries.first { $0.id == "tx_1" })
        let others = try #require(entries.first { $0.id == "tx_2" })
        #expect(credit.isIncome && !credit.settlement && credit.personId == nil)
        #expect(others.isForOthers && others.personId == nil && others.splitId == nil)
        #expect(try ctx.fetch(FetchDescriptor<Person>()).isEmpty)
    }
}
