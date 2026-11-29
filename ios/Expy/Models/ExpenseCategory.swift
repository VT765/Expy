import Foundation
import SwiftData

typealias ExpenseCategory = SchemaV6.ExpenseCategory

extension SchemaV6 {
    /// A debit (expense) or credit (income) category.
    @Model
    final class ExpenseCategory {
        @Attribute(.unique) var id: String
        /// "expense" or "credit"; transfers have no category.
        var kindRaw: String = TransactionKind.expense.rawValue
        var name: String
        var emoji: String
        var colorHex: String
        var order: Int
        var updatedAt: Date
        var deletedAt: Date?
        /// "emoji" (default), "symbol" or "image". `emoji` stays set as the text fallback.
        var iconKindRaw: String = CategoryIconKind.emoji.rawValue
        /// SF Symbol name when the icon is a symbol.
        var symbolName: String?
        /// File name in Application Support/CategoryIcons when the icon is a photo.
        var imageFile: String?
        /// Show the icon in greyscale to match the black and white theme.
        var monochrome: Bool = false

        init(id: String, kind: TransactionKind = .expense, name: String, emoji: String, colorHex: String, order: Int,
             updatedAt: Date, deletedAt: Date? = nil) {
            self.id = id
            self.kindRaw = kind.rawValue
            self.name = name
            self.emoji = emoji
            self.colorHex = colorHex
            self.order = order
            self.updatedAt = updatedAt
            self.deletedAt = deletedAt
        }

        var kind: TransactionKind {
            get { TransactionKind(rawValue: kindRaw) ?? .expense }
            set { kindRaw = newValue.rawValue }
        }

        var isCredit: Bool { kind == .credit }

        var iconKind: CategoryIconKind {
            get { CategoryIconKind(rawValue: iconKindRaw) ?? .emoji }
            set { iconKindRaw = newValue.rawValue }
        }
    }
}
