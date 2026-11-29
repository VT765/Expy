import Foundation
import SwiftData
import Testing
@testable import Expy

/// A store written by the previous version (SchemaV4) opens in the current
/// schema with every old entry counted as "Me" and every icon an emoji.
@MainActor
struct V5MigrationTests {
    @Test func v4StoreGainsForOthersAndIconDefaults() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("v4-\(UUID().uuidString).store")
        do {
            let schema = Schema(versionedSchema: SchemaV4.self)
            let container = try ModelContainer(for: schema, configurations: ModelConfiguration(schema: schema, url: url))
            let ctx = container.mainContext
            let day = TestData.date(2026, 11, 20)
            ctx.insert(SchemaV4.Entry(id: "tx_1", kindRaw: "expense", amountPaise: 19_500, categoryId: "cat_bills",
                                      note: "Recharge", date: day, createdAt: day, updatedAt: day))
            let brother = SchemaV4.ExpenseCategory(id: "cat_brother", name: "Brother", emoji: "👦", colorHex: "#5AC8FA", order: 11, updatedAt: day)
            ctx.insert(brother)
            try ctx.save()
        }
        let container = try ModelContainer(for: Persistence.schema, migrationPlan: ExpyMigrationPlan.self,
                                           configurations: ModelConfiguration(schema: Persistence.schema, url: url))
        let ctx = container.mainContext
        let entry = try #require(try ctx.fetch(FetchDescriptor<Entry>()).first)
        #expect(entry.amountPaise == 19_500)
        #expect(entry.forOthers == false)
        #expect(entry.isMySpending)
        let category = try #require(try ctx.fetch(FetchDescriptor<ExpenseCategory>()).first)
        #expect(category.name == "Brother")
        #expect(category.iconKind == .emoji)
        #expect(category.emoji == "👦")
        #expect(category.monochrome == false)
        #expect(category.imageFile == nil)
    }
}
