import Foundation
import SwiftData

typealias ExpenseGroup = SchemaV7.ExpenseGroup

extension SchemaV7 {
    /// People who share bills (a trip, a flat). You are always a member;
    /// `memberIds` lists the others (Person ids). Each group has its own
    /// symbol, colour and categories.
    @Model
    final class ExpenseGroup {
        @Attribute(.unique) var id: String
        var name: String
        /// An emoji.
        var symbol: String
        var colorHex: String
        /// Person ids, comma separated.
        var memberIdsRaw: String
        /// `[GroupCategory]` as JSON.
        var categoriesJSON: String
        var order: Int
        var createdAt: Date
        var updatedAt: Date
        var deletedAt: Date?

        init(id: String = "grp_\(UUID().uuidString.lowercased())", name: String, symbol: String, colorHex: String,
             memberIds: [String] = [], categories: [GroupCategory] = GroupCategory.defaults, order: Int, createdAt: Date = .now) {
            self.id = id
            self.name = name
            self.symbol = symbol
            self.colorHex = colorHex
            self.memberIdsRaw = memberIds.joined(separator: ",")
            self.categoriesJSON = GroupCategory.encode(categories)
            self.order = order
            self.createdAt = createdAt
            self.updatedAt = createdAt
        }

        var memberIds: [String] {
            get { memberIdsRaw.split(separator: ",").map(String.init) }
            set { memberIdsRaw = newValue.joined(separator: ",") }
        }

        var categories: [GroupCategory] {
            get { GroupCategory.decode(categoriesJSON) }
            set { categoriesJSON = GroupCategory.encode(newValue) }
        }
    }
}
