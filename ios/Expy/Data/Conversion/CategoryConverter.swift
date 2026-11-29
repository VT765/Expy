import Foundation

/// Turns an old person category (Brother, Parents…) into "Others" entries:
/// each live entry is marked for others, gets the category name appended to
/// its note ("Recharge · Brother") and moves to the replacement category;
/// then the category is removed. Pure model edits, so it's unit-tested
/// without a database; `DataStore` fetches, saves and remembers the result.
@MainActor
enum CategoryConverter {
    /// Live entries that a conversion would change.
    static func affected(_ category: ExpenseCategory, in entries: [Entry]) -> [Entry] {
        entries.filter { $0.categoryId == category.id && $0.deletedAt == nil }
    }

    /// "Recharge" + "Brother" → "Recharge · Brother"; an empty note becomes "Brother".
    static func note(_ note: String, adding name: String) -> String {
        let n = note.trimmingCharacters(in: .whitespaces)
        return n.isEmpty ? name : "\(n) · \(name)"
    }

    static func convert(_ category: ExpenseCategory, to replacementId: String, entries: [Entry], rules: [RecurringRule],
                        budget: Budget?, now: Date = .now) -> CategoryConversion {
        let targets = affected(category, in: entries)
        let before = targets.map { CategoryConversion.EntryBefore(id: $0.id, categoryId: $0.categoryId, note: $0.note, forOthers: $0.forOthers) }
        for e in targets {
            e.note = note(e.note, adding: category.name)
            e.categoryId = replacementId
            if e.kind == .expense { e.forOthers = true }
            e.updatedAt = now
        }
        let movedRules = rules.filter { $0.categoryId == category.id && $0.deletedAt == nil }
        for r in movedRules {
            r.categoryId = replacementId
            r.updatedAt = now
        }
        let budgetWasActive = budget.map { $0.deletedAt == nil } ?? false
        if let budget, budgetWasActive {
            budget.deletedAt = now
            budget.updatedAt = now
        }
        category.deletedAt = now
        category.updatedAt = now
        return CategoryConversion(categoryId: category.id, categoryName: category.name, replacementId: replacementId,
                                  entries: before, ruleIds: movedRules.map(\.id), budgetWasActive: budgetWasActive, date: now)
    }

    /// Restores the entries, rules, budget and category exactly as they were.
    static func undo(_ c: CategoryConversion, category: ExpenseCategory?, entries: [Entry], rules: [RecurringRule],
                     budget: Budget?, now: Date = .now) {
        let byId = Dictionary(entries.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        for b in c.entries {
            guard let e = byId[b.id] else { continue }
            e.categoryId = b.categoryId
            e.note = b.note
            e.forOthers = b.forOthers
            e.updatedAt = now
        }
        for r in rules where c.ruleIds.contains(r.id) {
            r.categoryId = c.categoryId
            r.updatedAt = now
        }
        if c.budgetWasActive, let budget {
            budget.deletedAt = nil
            budget.updatedAt = now
        }
        category?.deletedAt = nil
        category?.updatedAt = now
    }
}
