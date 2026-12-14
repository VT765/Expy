import Foundation
import SwiftData
import Testing
@testable import Expy

/// Analytics' companies, people and spent-on-others lines.
@MainActor
struct MoneyLinesTests {
    private let jan = DateRange(start: Date(timeIntervalSince1970: 0), end: .distantFuture, label: "All")

    private func setup() throws -> (ModelContext, Person, Person, Person) {
        let container = try ModelContainer(for: Schema(versionedSchema: SchemaV6.self),
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let ctx = ModelContext(container)
        let vansh = Person(name: "Vansh", order: 0), pappa = Person(name: "Pappa", order: 1), valtora = Person(name: "Valtora", order: 2)
        [vansh, pappa, valtora].forEach(ctx.insert)
        return (ctx, vansh, pappa, valtora)
    }

    private func entry(_ ctx: ModelContext, _ kind: TransactionKind, _ rupees: Int, person: Person?, forOthers: Bool = false,
                       settlement: Bool = false) -> Entry {
        let e = Entry(kind: kind, amountPaise: rupees * 100, categoryId: "cat_food", note: "", date: .now)
        e.personId = person?.id
        e.forOthers = forOthers
        e.settlement = settlement
        ctx.insert(e)
        return e
    }

    @Test func companiesAndPeopleAreKeptApart() throws {
        let (ctx, vansh, pappa, valtora) = try setup()
        let entries = [
            entry(ctx, .expense, 600, person: vansh, forOthers: true),
            entry(ctx, .credit, 800, person: pappa, settlement: true),     // borrowed from Pappa
            entry(ctx, .expense, 6480, person: valtora, forOthers: true),
            entry(ctx, .credit, 2200, person: valtora, settlement: true),  // Valtora paid some back
        ]
        let people = [vansh, pappa, valtora]
        let companies = MoneyLines.companies(entries, people: people, companyIds: [valtora.id])
        #expect(companies == [MoneyLines.Company(id: valtora.id, name: "Valtora", spent: 6480, paidBack: 2200, owed: 4280)])
        let owed = MoneyLines.owed(entries, people: people, companyIds: [valtora.id])
        #expect(owed.map(\.name) == ["Vansh", "Pappa"])
        #expect(owed.map(\.owed) == [600, -800])
        let spent = MoneyLines.spentOnOthers(entries, range: jan, people: people, companyIds: [valtora.id])
        #expect(spent == [MoneyLines.Spent(id: vansh.id, name: "Vansh", total: 600)])
    }

    @Test func companyMarksToggle() {
        let raw = Companies.toggling("a", in: "")
        #expect(Companies.ids(raw) == ["a"])
        #expect(Companies.ids(Companies.toggling("a", in: raw)).isEmpty)
    }
}
