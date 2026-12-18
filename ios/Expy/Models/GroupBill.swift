import Foundation
import SwiftData

typealias GroupBill = SchemaV7.GroupBill

extension SchemaV7 {
    /// One bill in a group: who paid, and each member's share. `GroupMember.me`
    /// stands for you. A settlement is a payment between two members: the
    /// payer gives the whole amount to the one member in `shares`.
    /// Group bills live apart from personal entries and account balances.
    @Model
    final class GroupBill {
        @Attribute(.unique) var id: String
        var groupId: String
        var amountPaise: Int
        var note: String
        /// A `GroupCategory` id; empty for settlements.
        var categoryId: String
        var date: Date
        var payerId: String
        /// `[memberId: paise]` as JSON.
        var sharesJSON: String
        var isSettlement: Bool
        var createdAt: Date
        var updatedAt: Date
        var deletedAt: Date?

        init(id: String = "gb_\(UUID().uuidString.lowercased())", groupId: String, amountPaise: Int, note: String, categoryId: String,
             date: Date, payerId: String, shares: [String: Int], isSettlement: Bool = false, createdAt: Date = .now) {
            self.id = id
            self.groupId = groupId
            self.amountPaise = amountPaise
            self.note = note
            self.categoryId = categoryId
            self.date = date
            self.payerId = payerId
            self.sharesJSON = GroupBill.encode(shares)
            self.isSettlement = isSettlement
            self.createdAt = createdAt
            self.updatedAt = createdAt
        }

        var shares: [String: Int] {
            get { (try? JSONDecoder().decode([String: Int].self, from: Data(sharesJSON.utf8))) ?? [:] }
            set { sharesJSON = GroupBill.encode(newValue) }
        }

        /// My part of the bill, in paise.
        var myShare: Int { shares[GroupMember.me] ?? 0 }

        static func encode(_ shares: [String: Int]) -> String {
            (try? JSONEncoder().encode(shares)).flatMap { String(data: $0, encoding: .utf8) } ?? "{}"
        }
    }
}
