import Foundation

struct GroupDTO: Codable {
    var id: String, name: String, symbol: String, colorHex: String, memberIds: String, categories: String
    var order: Int, createdAt: Int64, updatedAt: Int64
    var deletedAt: Int64?

    init(_ g: ExpenseGroup) {
        id = g.id; name = g.name; symbol = g.symbol; colorHex = g.colorHex; memberIds = g.memberIdsRaw
        categories = g.categoriesJSON; order = g.order; createdAt = g.createdAt.epochMs; updatedAt = g.updatedAt.epochMs
        deletedAt = g.deletedAt?.epochMs
    }

    func apply(to g: ExpenseGroup) {
        g.name = name; g.symbol = symbol; g.colorHex = colorHex; g.memberIdsRaw = memberIds; g.categoriesJSON = categories
        g.order = order; g.updatedAt = Date(epochMs: updatedAt); g.deletedAt = deletedAt.map(Date.init(epochMs:))
    }

    func make() -> ExpenseGroup {
        let g = ExpenseGroup(id: id, name: name, symbol: symbol, colorHex: colorHex, order: order, createdAt: Date(epochMs: createdAt))
        apply(to: g)
        return g
    }
}
