import Foundation
import SwiftData

extension DataStore {
    var activeGroups: [ExpenseGroup] {
        fetch(ExpenseGroup.self, #Predicate { $0.deletedAt == nil }).sorted { $0.order < $1.order }
    }

    func group(_ id: String) -> ExpenseGroup? { fetch(ExpenseGroup.self, #Predicate { $0.id == id }).first }

    func groupBill(_ id: String) -> GroupBill? { fetch(GroupBill.self, #Predicate { $0.id == id }).first }

    func bills(inGroup id: String) -> [GroupBill] {
        fetch(GroupBill.self, #Predicate { $0.groupId == id && $0.deletedAt == nil }).sorted { $0.date > $1.date }
    }

    @discardableResult
    func addGroup(name: String, symbol: String, colorHex: String, memberIds: [String], categories: [GroupCategory]) -> ExpenseGroup {
        let order = (fetch(ExpenseGroup.self).map(\.order).max() ?? -1) + 1
        let g = ExpenseGroup(name: name, symbol: symbol, colorHex: colorHex, memberIds: memberIds, categories: categories, order: order)
        context.insert(g)
        saveGroups()
        return g
    }

    func updateGroup(_ g: ExpenseGroup, name: String, symbol: String, colorHex: String, memberIds: [String], categories: [GroupCategory]) {
        g.name = name
        g.symbol = symbol
        g.colorHex = colorHex
        g.memberIds = memberIds
        g.categories = categories
        g.updatedAt = .now
        saveGroups()
    }

    /// Soft-deletes the group and its bills.
    func deleteGroup(_ g: ExpenseGroup) {
        let now = Date.now
        g.deletedAt = now
        g.updatedAt = now
        for b in bills(inGroup: g.id) { b.deletedAt = now; b.updatedAt = now }
        saveGroups()
    }

    @discardableResult
    func addGroupBill(groupId: String, amountPaise: Int, note: String, categoryId: String, date: Date,
                      payerId: String, shares: [String: Int], isSettlement: Bool = false) -> GroupBill {
        let b = GroupBill(groupId: groupId, amountPaise: amountPaise, note: note, categoryId: categoryId, date: date,
                          payerId: payerId, shares: shares, isSettlement: isSettlement)
        context.insert(b)
        saveGroups()
        return b
    }

    func updateGroupBill(_ b: GroupBill, amountPaise: Int, note: String, categoryId: String, date: Date, payerId: String, shares: [String: Int]) {
        b.amountPaise = amountPaise
        b.note = note
        b.categoryId = categoryId
        b.date = date
        b.payerId = payerId
        b.shares = shares
        b.updatedAt = .now
        saveGroups()
    }

    func deleteGroupBill(_ b: GroupBill) {
        b.deletedAt = .now
        b.updatedAt = .now
        saveGroups()
    }

    func restoreGroupBill(_ b: GroupBill) {
        b.deletedAt = nil
        b.updatedAt = .now
        saveGroups()
    }

    /// Saves and queues an iCloud backup (groups are in the backup file).
    private func saveGroups() {
        save()
        CloudBackup.shared.scheduleBackup()
    }
}
