import Foundation
import SwiftData

typealias Person = SchemaV6.Person

extension SchemaV6 {
    /// Someone you pay for and who pays you back (a roommate, a friend).
    /// What they owe = their shares of your expenses minus what they've repaid.
    @Model
    final class Person {
        @Attribute(.unique) var id: String
        var name: String
        var order: Int
        var updatedAt: Date
        var deletedAt: Date?

        init(id: String = "per_\(UUID().uuidString.lowercased())", name: String, order: Int, updatedAt: Date = .now) {
            self.id = id
            self.name = name
            self.order = order
            self.updatedAt = updatedAt
        }
    }
}
