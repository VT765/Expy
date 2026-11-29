import Foundation

struct CategoryDTO: Codable {
    var id: String, name: String, emoji: String, color: String?, order: Int
    /// "expense" or "credit"; missing in older backups (= expense).
    var kind: String?
    /// Icon (all optional; older backups have only the emoji).
    var iconKind: String?
    var symbolName: String?
    var monochrome: Bool?
    /// A photo icon's JPEG, base64, so it survives a restore on another phone.
    var iconImage: String?
    var updatedAt: Int64
    var deletedAt: Int64?

    init(_ c: ExpenseCategory) {
        id = c.id; name = c.name; emoji = c.emoji; color = c.colorHex; order = c.order; kind = c.kindRaw
        iconKind = c.iconKindRaw; symbolName = c.symbolName; monochrome = c.monochrome
        iconImage = c.imageFile.flatMap(CategoryIconStore.data)?.base64EncodedString()
        updatedAt = c.updatedAt.epochMs; deletedAt = c.deletedAt?.epochMs
    }

    func apply(to c: ExpenseCategory) {
        c.kindRaw = kind ?? TransactionKind.expense.rawValue
        c.iconKindRaw = iconKind ?? CategoryIconKind.emoji.rawValue
        c.symbolName = symbolName
        c.monochrome = monochrome ?? false
        if let iconImage, let data = Data(base64Encoded: iconImage) {
            CategoryIconStore.delete(c.imageFile)
            c.imageFile = CategoryIconStore.save(data)
        } else if c.iconKind == .image, c.imageFile == nil {
            c.iconKind = .emoji
        }
        c.name = name; c.emoji = emoji; c.colorHex = color ?? "#9DB0C4"; c.order = order
        c.updatedAt = Date(epochMs: updatedAt); c.deletedAt = deletedAt.map(Date.init(epochMs:))
    }

    func make() -> ExpenseCategory {
        let c = ExpenseCategory(id: id, kind: TransactionKind(rawValue: kind ?? "") ?? .expense, name: name, emoji: emoji, colorHex: color ?? "#9DB0C4", order: order, updatedAt: Date(epochMs: updatedAt))
        apply(to: c)
        return c
    }
}
