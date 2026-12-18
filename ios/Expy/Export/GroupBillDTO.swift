import Foundation

struct GroupBillDTO: Codable {
    var id: String, groupId: String, amountPaise: Int, note: String, categoryId: String, date: Int64
    var payerId: String, shares: String, isSettlement: Bool, createdAt: Int64, updatedAt: Int64
    var deletedAt: Int64?

    init(_ b: GroupBill) {
        id = b.id; groupId = b.groupId; amountPaise = b.amountPaise; note = b.note; categoryId = b.categoryId
        date = b.date.epochMs; payerId = b.payerId; shares = b.sharesJSON; isSettlement = b.isSettlement
        createdAt = b.createdAt.epochMs; updatedAt = b.updatedAt.epochMs; deletedAt = b.deletedAt?.epochMs
    }

    func apply(to b: GroupBill) {
        b.groupId = groupId; b.amountPaise = amountPaise; b.note = note; b.categoryId = categoryId; b.date = Date(epochMs: date)
        b.payerId = payerId; b.sharesJSON = shares; b.isSettlement = isSettlement
        b.updatedAt = Date(epochMs: updatedAt); b.deletedAt = deletedAt.map(Date.init(epochMs:))
    }

    func make() -> GroupBill {
        let b = GroupBill(id: id, groupId: groupId, amountPaise: amountPaise, note: note, categoryId: categoryId,
                          date: Date(epochMs: date), payerId: payerId, shares: [:], isSettlement: isSettlement, createdAt: Date(epochMs: createdAt))
        apply(to: b)
        return b
    }
}
