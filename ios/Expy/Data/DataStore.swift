import Foundation
import SwiftData

/// All writes go through here and land in SwiftData immediately (on-device
/// only). Reads in views use @Query.
@MainActor
final class DataStore {
    static let shared = DataStore()
    let context: ModelContext

    private init() {
        context = Persistence.container.mainContext
        context.autosaveEnabled = true
        seedIfNeeded()
        // Photo icons no category uses any more (a converted category keeps its file for undo).
        CategoryIconStore.prune(keeping: Set(fetch(ExpenseCategory.self).compactMap(\.imageFile)))
    }

    // MARK: - Lookups

    func fetch<T: PersistentModel>(_ type: T.Type, _ predicate: Predicate<T>? = nil) -> [T] {
        (try? context.fetch(FetchDescriptor<T>(predicate: predicate))) ?? []
    }

    var settings: AppSettings {
        if let s = fetch(AppSettings.self).first { return s }
        let s = AppSettings()
        context.insert(s)
        return s
    }

    func entry(_ id: String) -> Entry? { fetch(Entry.self, #Predicate { $0.id == id }).first }
    func category(_ id: String) -> ExpenseCategory? { fetch(ExpenseCategory.self, #Predicate { $0.id == id }).first }
    func budget(_ id: String) -> Budget? { fetch(Budget.self, #Predicate { $0.id == id }).first }
    func recurringRule(_ id: String) -> RecurringRule? { fetch(RecurringRule.self, #Predicate { $0.id == id }).first }
    func person(_ id: String) -> Person? { fetch(Person.self, #Predicate { $0.id == id }).first }

    /// Live categories of one kind, in their order.
    func categories(_ kind: TransactionKind) -> [ExpenseCategory] {
        activeCategories.filter { $0.kind == kind }
    }

    var activeCategories: [ExpenseCategory] {
        fetch(ExpenseCategory.self, #Predicate { $0.deletedAt == nil }).sorted { $0.order < $1.order }
    }

    private func seedIfNeeded() {
        let existing = Set(fetch(ExpenseCategory.self).map(\.id))
        for d in Defaults.allCategories where !existing.contains(d.id) {
            context.insert(ExpenseCategory(id: d.id, kind: d.kind, name: d.name, emoji: d.emoji, colorHex: d.color, order: d.order,
                                           updatedAt: Defaults.epoch))
        }
        if fetch(Account.self).isEmpty {
            context.insert(Account(id: Defaults.cashAccountId, name: "Cash", kind: .cash, openingBalancePaise: 0, openingDate: Defaults.epoch, order: 0))
        }
        _ = settings
        save()
    }

    func save() { try? context.save() }

    /// Saves a user-visible change and re-checks budget alerts.
    private func commit() {
        save()
        BudgetAlerts.shared.scheduleCheck()
        CloudBackup.shared.scheduleBackup()
        WidgetSync.shared.refresh()
    }

    // MARK: - Entries

    /// Logs an expense, credit or transfer. Amounts are rupees, stored as paise.
    @discardableResult
    func addEntry(kind: TransactionKind, amount: Double, categoryId: String, note: String, date: Date,
                  accountId: String? = nil, toAccountId: String? = nil, recurringRuleId: String? = nil,
                  forOthers: Bool = false, personId: String? = nil, splitId: String? = nil, settlement: Bool = false) -> Entry {
        let now = Date.now
        // Lent / Borrowed money is between you and a person, whatever path logged it.
        let lent = Defaults.isPersonMoney(kind: kind, categoryId: categoryId)
        let settles = lent || (kind == .credit && settlement)
        let e = Entry(kind: kind, amountPaise: Money.paise(amount), categoryId: categoryId,
                      note: note.trimmingCharacters(in: .whitespacesAndNewlines), date: date, accountId: accountId,
                      toAccountId: kind == .transfer ? toAccountId : nil, recurringRuleId: recurringRuleId,
                      forOthers: kind == .expense && forOthers && !lent,
                      personId: (kind == .expense && forOthers) || settles ? personId : nil,
                      splitId: lent ? nil : splitId, settlement: settles, createdAt: now, updatedAt: now)
        context.insert(e)
        commit()
        return e
    }

    func updateEntry(_ e: Entry, kind: TransactionKind, amount: Double, categoryId: String, note: String, date: Date,
                     accountId: String?, toAccountId: String? = nil, forOthers: Bool? = nil, personId: String?? = nil) {
        // A repayment stays one only while it stays a credit.
        if kind != e.kind || kind != .credit || Self.leavesBorrowed(e, for: categoryId) { e.settlement = false }
        e.kind = kind
        if let forOthers { e.forOthers = forOthers }
        if let personId { e.personId = personId }
        if kind != .expense { e.forOthers = false }
        // Lent / Borrowed money is between you and a person.
        if Defaults.isPersonMoney(kind: kind, categoryId: categoryId) {
            e.settlement = true
            e.forOthers = false
            e.splitId = nil
        }
        // Only a share for others, a loan or a repayment belongs to a person.
        if !e.isForOthers && !e.settlement { e.personId = nil }
        e.amount = amount
        e.categoryId = categoryId
        e.note = note.trimmingCharacters(in: .whitespacesAndNewlines)
        e.date = date
        e.accountId = accountId
        e.toAccountId = kind == .transfer ? toAccountId : nil
        e.updatedAt = Date.now
        commit()
    }

    /// A borrow moved to another credit category becomes plain income again.
    private static func leavesBorrowed(_ e: Entry, for categoryId: String) -> Bool {
        e.categoryId == Defaults.borrowedCategoryId && categoryId != Defaults.borrowedCategoryId
    }

    /// Re-logs the same expense now (swipe right / context menu).
    @discardableResult
    func duplicateEntry(_ e: Entry) -> Entry {
        addEntry(kind: e.kind, amount: e.amount, categoryId: e.categoryId, note: e.note, date: Date.now,
                 accountId: e.accountId, toAccountId: e.toAccountId, forOthers: e.forOthers, personId: e.personId,
                 settlement: e.settlement)
    }

    // MARK: - Splits (my part + each person's share, saved as linked entries)

    /// Every live part of a split, mine first; just `e` when it isn't split.
    func splitParts(of e: Entry) -> [Entry] {
        guard let sid = e.splitId else { return [e] }
        let parts = fetch(Entry.self, #Predicate { $0.splitId == sid && $0.deletedAt == nil })
        return parts.count > 1 ? Self.mineFirst(parts) : [e]
    }

    /// My part first, then the shares in the order they were made.
    nonisolated static func mineFirst(_ parts: [Entry]) -> [Entry] {
        parts.sorted { a, b in a.forOthers != b.forOthers ? !a.forOthers : a.createdAt < b.createdAt }
    }

    /// One person's share of a split: who, and how much (nil = all of it,
    /// only when it's the one share).
    struct Share {
        var personId: String?
        var amount: Double?
    }

    /// Saves an edited entry that may be (or become) split: one expense, one
    /// share for others, or my part plus each person's share, linked by a
    /// split id. `personId` is who a loan, borrow or repayment is with.
    /// Reuses `existing` entries where it can and deletes the parts no longer
    /// needed. Returns what's live.
    @discardableResult
    func saveSplittable(_ existing: [Entry], kind: TransactionKind, total: Double, forOthers: Bool, shares: [Share],
                        personId: String?, categoryId: String, note: String, date: Date,
                        accountId: String?, toAccountId: String?) -> [Entry] {
        let splitting = kind == .expense && forOthers && !Defaults.isPersonMoney(kind: kind, categoryId: categoryId) && !shares.isEmpty
        let parts = splitting ? OthersSplit.split(total: total, shares: shares.map(\.amount)) : (mine: total, shares: [])
        // What each live part will be: (amount, is a share, person).
        var wanted: [(amount: Double, share: Bool, personId: String?)] = []
        if parts.mine > 0 || parts.shares.allSatisfy({ $0 <= 0 }) { wanted.append((parts.mine, false, nil)) }
        for (i, amount) in parts.shares.enumerated() where amount > 0 { wanted.append((amount, true, shares[i].personId)) }
        // Reuse entries: my part for mine, shares in order, then anything left.
        var pool = Self.mineFirst(existing)
        func take(share: Bool) -> Entry? {
            let i = pool.firstIndex { $0.forOthers == share } ?? (pool.isEmpty ? nil : 0)
            return i.map { pool.remove(at: $0) }
        }
        let reused = wanted.map { take(share: $0.share) }
        let splitId = wanted.count > 1 ? (existing.compactMap(\.splitId).first ?? "split_\(UUID().uuidString.lowercased())") : nil
        let now = Date.now
        var live: [Entry] = []
        for (i, w) in wanted.enumerated() {
            let e = reused[i] ?? {
                let n = Entry(kind: kind, amountPaise: 0, categoryId: categoryId, note: "", date: date, createdAt: now, updatedAt: now)
                context.insert(n)
                return n
            }()
            if kind != e.kind || kind != .credit || Self.leavesBorrowed(e, for: categoryId) { e.settlement = false }
            e.kind = kind
            e.amount = w.amount
            e.categoryId = categoryId
            e.note = note.trimmingCharacters(in: .whitespacesAndNewlines)
            e.date = date
            e.accountId = accountId
            e.toAccountId = kind == .transfer ? toAccountId : nil
            e.forOthers = w.share
            e.splitId = splitId
            if Defaults.isPersonMoney(kind: kind, categoryId: categoryId) { e.settlement = true }
            // Only a share, a loan, a borrow or a repayment belongs to a person.
            e.personId = w.share ? w.personId : e.settlement ? personId : nil
            e.deletedAt = nil
            e.updatedAt = now
            live.append(e)
        }
        for e in pool {
            e.deletedAt = now
            e.updatedAt = now
        }
        commit()
        return live
    }

    /// Logs a new expense split between me and several people, linked by a
    /// split id (Tap). One share with nil amount means all of it is theirs.
    @discardableResult
    func addSplit(kind: TransactionKind, total: Double, shares: [Share], categoryId: String, note: String, date: Date,
                  accountId: String?) -> [Entry] {
        let parts = OthersSplit.split(total: total, shares: shares.map(\.amount))
        let count = (parts.mine > 0 ? 1 : 0) + parts.shares.filter { $0 > 0 }.count
        let sid = count > 1 ? "split_\(UUID().uuidString.lowercased())" : nil
        var made: [Entry] = []
        if parts.mine > 0 {
            made.append(addEntry(kind: kind, amount: parts.mine, categoryId: categoryId, note: note, date: date,
                                 accountId: accountId, splitId: sid))
        }
        for (i, amount) in parts.shares.enumerated() where amount > 0 {
            made.append(addEntry(kind: kind, amount: amount, categoryId: categoryId, note: note, date: date,
                                 accountId: accountId, forOthers: true, personId: shares[i].personId, splitId: sid))
        }
        return made
    }

    /// Deletes several entries at once (both halves of a split), for one Undo.
    func deleteEntries(_ entries: [Entry]) {
        let now = Date.now
        for e in entries { e.deletedAt = now; e.updatedAt = now }
        commit()
    }

    func restoreEntries(_ entries: [Entry]) {
        let now = Date.now
        for e in entries { e.deletedAt = nil; e.updatedAt = now }
        commit()
    }

    /// Logs a split again now, as a new linked pair.
    @discardableResult
    func duplicateSplit(_ parts: [Entry]) -> [Entry] {
        guard parts.count > 1 else { return parts.map(duplicateEntry) }
        let sid = "split_\(UUID().uuidString.lowercased())"
        return parts.map { e in
            addEntry(kind: e.kind, amount: e.amount, categoryId: e.categoryId, note: e.note, date: .now, accountId: e.accountId,
                     forOthers: e.forOthers, personId: e.personId, splitId: sid)
        }
    }

    /// Me ⇄ Others for an expense (History's long-press menu).
    func setForOthers(_ e: Entry, _ forOthers: Bool) {
        guard e.kind == .expense else { return }
        e.forOthers = forOthers
        if !forOthers { e.personId = nil }
        e.updatedAt = .now
        commit()
    }

    func moveEntry(_ e: Entry, toAccount accountId: String?) {
        e.accountId = accountId
        e.updatedAt = Date.now
        commit()
    }

    /// How many entries each category has had over the last `days` days.
    func categoryUsage(days: Int = 60, now: Date = .now) -> [String: Int] {
        let since = Calendar.current.date(byAdding: .day, value: -days, to: now) ?? .distantPast
        let entries = fetch(Entry.self, #Predicate { $0.deletedAt == nil && $0.date >= since })
        return entries.reduce(into: [:]) { $0[$1.categoryId, default: 0] += 1 }
    }

    /// Most recent distinct notes used with a category, newest first.
    func recentNotes(categoryId: String, limit: Int = 4) -> [String] {
        var d = FetchDescriptor<Entry>(predicate: #Predicate { $0.categoryId == categoryId && $0.deletedAt == nil && $0.note != "" },
                                       sortBy: [SortDescriptor(\.date, order: .reverse)])
        d.fetchLimit = 40
        var seen = Set<String>()
        return ((try? context.fetch(d)) ?? []).compactMap { e in
            let key = e.note.lowercased()
            return seen.insert(key).inserted ? e.note : nil
        }
        .prefix(limit).map { $0 }
    }

    func deleteEntry(_ e: Entry) {
        e.deletedAt = Date.now
        e.updatedAt = Date.now
        commit()
    }

    func restoreEntry(_ e: Entry) {
        e.deletedAt = nil
        e.updatedAt = Date.now
        commit()
    }

    // MARK: - People

    var activePeople: [Person] {
        fetch(Person.self, #Predicate { $0.deletedAt == nil }).sorted { $0.order < $1.order }
    }

    /// Adds someone to split with, or brings back a deleted person of the same name.
    @discardableResult
    func addPerson(name: String) -> Person {
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if let same = fetch(Person.self).first(where: { $0.name.caseInsensitiveCompare(name) == .orderedSame }) {
            if same.deletedAt != nil { same.deletedAt = nil; same.updatedAt = .now; commit() }
            return same
        }
        let order = (fetch(Person.self).map(\.order).max() ?? -1) + 1
        let p = Person(name: name, order: order)
        context.insert(p)
        commit()
        return p
    }

    func renamePerson(_ p: Person, to name: String) {
        p.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        p.updatedAt = .now
        commit()
    }

    /// Removes a person from the list. Their shares stay "for others", just
    /// no longer tied to anyone; their repayments become ordinary credits.
    func deletePerson(_ p: Person) {
        let id = p.id
        let now = Date.now
        for e in fetch(Entry.self, #Predicate { $0.personId == id }) {
            e.personId = nil
            e.settlement = false
            e.updatedAt = now
        }
        p.deletedAt = now
        p.updatedAt = now
        commit()
    }

    /// Records `person` paying you back: a credit into `accountId` that
    /// lowers what they owe and isn't counted as income.
    @discardableResult
    func settleUp(_ person: Person, amount: Double, accountId: String?, date: Date, note: String = "") -> Entry {
        addEntry(kind: .credit, amount: amount, categoryId: Defaults.otherCreditCategoryId, note: note, date: date,
                 accountId: accountId, personId: person.id, settlement: true)
    }

    /// Records money between you and `person` from their page: lending to
    /// them, borrowing from them, or paying back what you borrowed.
    @discardableResult
    func personMoney(_ person: Person, kind: TransactionKind, categoryId: String, amount: Double,
                     accountId: String?, date: Date, note: String = "") -> Entry {
        addEntry(kind: kind, amount: amount, categoryId: categoryId, note: note, date: date,
                 accountId: accountId, personId: person.id, settlement: true)
    }

    // MARK: - Categories

    /// Creates or updates a category and its icon; a replaced photo icon's file is deleted.
    func saveCategory(id: String?, kind: TransactionKind, name: String, icon: CategoryIconSpec) {
        let now = Date.now
        let c: ExpenseCategory
        if let id, let existing = category(id) {
            c = existing
            if c.imageFile != icon.imageFile { CategoryIconStore.delete(c.imageFile) }
            c.deletedAt = nil
        } else {
            let order = (fetch(ExpenseCategory.self).filter { $0.kind == kind }.map(\.order).max() ?? -1) + 1
            let prefix = kind == .credit ? "inc" : "cat"
            c = ExpenseCategory(id: "\(prefix)_\(UUID().uuidString.lowercased())", kind: kind, name: name, emoji: icon.emoji,
                                colorHex: icon.colorHex, order: order, updatedAt: now)
            context.insert(c)
        }
        c.name = name
        c.emoji = icon.emoji
        c.colorHex = icon.colorHex
        c.iconKind = icon.kind
        c.symbolName = icon.symbolName
        c.imageFile = icon.imageFile
        c.monochrome = icon.monochrome
        c.updatedAt = now
        commit()
    }

    /// Soft-deletes a category; its entries move to "Other" (or "Other income").
    func deleteCategory(_ c: ExpenseCategory) {
        guard !Defaults.isFallback(c.id) else { return }
        let fallback = Defaults.fallbackCategoryId(for: c.kind)
        let now = Date.now
        c.deletedAt = now; c.updatedAt = now
        CategoryIconStore.delete(c.imageFile)
        c.imageFile = nil
        if c.iconKind == .image { c.iconKind = .emoji }
        let cid = c.id
        for e in fetch(Entry.self, #Predicate { $0.categoryId == cid && $0.deletedAt == nil }) {
            e.categoryId = fallback; e.updatedAt = now
        }
        if let b = budget("budget_\(cid)"), b.deletedAt == nil {
            b.deletedAt = now; b.updatedAt = now
        }
        commit()
    }

    // MARK: - Convert to Others

    private static let lastConversionKey = "lastCategoryConversion"

    /// The most recent "Convert to Others", if it can still be undone.
    var lastConversion: CategoryConversion? {
        UserDefaults.standard.data(forKey: Self.lastConversionKey).flatMap { try? JSONDecoder().decode(CategoryConversion.self, from: $0) }
    }

    /// How many entries converting `category` would change.
    func conversionCount(_ category: ExpenseCategory) -> Int {
        let id = category.id
        return fetch(Entry.self, #Predicate { $0.categoryId == id && $0.deletedAt == nil }).count
    }

    @discardableResult
    func convertToOthers(_ category: ExpenseCategory, replacementId: String) -> CategoryConversion {
        let budgetId = "budget_\(category.id)"
        let c = CategoryConverter.convert(category, to: replacementId, entries: fetch(Entry.self), rules: fetch(RecurringRule.self),
                                          budget: budget(budgetId))
        UserDefaults.standard.set(try? JSONEncoder().encode(c), forKey: Self.lastConversionKey)
        commit()
        return c
    }

    func undoLastConversion() {
        guard let c = lastConversion else { return }
        CategoryConverter.undo(c, category: category(c.categoryId), entries: fetch(Entry.self), rules: fetch(RecurringRule.self),
                               budget: budget("budget_\(c.categoryId)"))
        UserDefaults.standard.removeObject(forKey: Self.lastConversionKey)
        commit()
    }

    func reorderCategories(_ ordered: [ExpenseCategory]) {
        let now = Date.now
        for (i, c) in ordered.enumerated() where c.order != i {
            c.order = i; c.updatedAt = now
        }
        commit()
    }

    // MARK: - Accounts

    var activeAccounts: [Account] {
        fetch(Account.self, #Predicate { $0.deletedAt == nil }).sorted { $0.order < $1.order }
    }

    func account(_ id: String) -> Account? { fetch(Account.self, #Predicate { $0.id == id }).first }

    func saveAccount(id: String?, name: String, kind: AccountKind, openingBalance: Double, openingDate: Date) {
        let now = Date.now
        if let id, let a = account(id) {
            a.name = name; a.kind = kind; a.openingBalance = openingBalance; a.openingDate = openingDate; a.updatedAt = now
        } else {
            let order = (fetch(Account.self).map(\.order).max() ?? -1) + 1
            context.insert(Account(name: name, kind: kind, openingBalancePaise: Money.paise(openingBalance),
                                   openingDate: openingDate, order: order))
        }
        commit()
    }

    /// Removes the account; its entries stay but become unassigned.
    func deleteAccount(_ a: Account) {
        let id = a.id
        for e in fetch(Entry.self, #Predicate { $0.accountId == id }) { e.accountId = nil }
        for e in fetch(Entry.self, #Predicate { $0.toAccountId == id }) { e.toAccountId = nil }
        a.deletedAt = Date.now
        commit()
    }

    /// Opening balance plus the effect of every live entry dated on/after the opening date, in exact paise.
    static func balancePaise(of a: Account, entries: [Entry]) -> Int {
        entries.reduce(a.openingBalancePaise) { sum, e in
            guard e.deletedAt == nil, e.date >= a.openingDate else { return sum }
            return sum + e.balanceEffect(on: a.id)
        }
    }

    /// Rupees (see `balancePaise`).
    static func balance(of a: Account, entries: [Entry]) -> Double { Money.rupees(balancePaise(of: a, entries: entries)) }

    /// Bulk insert from a bank statement import.
    func importEntries(_ rows: [(kind: TransactionKind, amount: Double, date: Date, note: String, categoryId: String)], accountId: String) {
        let now = Date.now
        for r in rows {
            context.insert(Entry(kind: r.kind, amountPaise: Money.paise(r.amount), categoryId: r.categoryId, note: r.note, date: r.date,
                                 accountId: accountId, settlement: Defaults.isPersonMoney(kind: r.kind, categoryId: r.categoryId),
                                 createdAt: now, updatedAt: now))
        }
        commit()
    }

    // MARK: - Budgets & settings

    /// categoryId nil = overall monthly budget; amount 0 removes it.
    func setBudget(categoryId: String?, amount: Double) {
        let id = categoryId.map { "budget_\($0)" } ?? "budget_total"
        let now = Date.now
        let b = budget(id) ?? {
            let nb = Budget(id: id, categoryId: categoryId, amountPaise: 0, updatedAt: now)
            context.insert(nb)
            return nb
        }()
        b.amount = amount
        b.updatedAt = now
        b.deletedAt = amount > 0 ? nil : now
        commit()
    }

    func updateSettings(_ change: (AppSettings) -> Void) {
        let s = settings
        change(s)
        s.updatedAt = Date.now
        commit()
    }

    // MARK: - Backup / reset

    /// Merges a validated backup; newer copies win, backup entries are stamped now.
    func importBackup(_ b: BackupFile) {
        let now = Date.now.epochMs
        for var d in b.transactions {
            d.updatedAt = now
            if let e = entry(d.id) { d.apply(to: e) } else { context.insert(d.make()) }
        }
        for var d in b.categories {
            d.updatedAt = now
            if let c = category(d.id) { d.apply(to: c) } else { context.insert(d.make()) }
        }
        for var d in b.budgets {
            d.updatedAt = now
            if let x = budget(d.id) { d.apply(to: x) } else { context.insert(d.make()) }
        }
        if var d = b.settings {
            d.updatedAt = now
            d.apply(to: settings)
        }
        for var d in b.accounts ?? [] {
            d.updatedAt = now
            if let a = account(d.id) { d.apply(to: a) } else { context.insert(d.make()) }
        }
        for var d in b.recurring ?? [] {
            d.updatedAt = now
            if let r = recurringRule(d.id) { d.apply(to: r) } else { context.insert(d.make()) }
        }
        for var d in b.people ?? [] {
            d.updatedAt = now
            if let p = person(d.id) { d.apply(to: p) } else { context.insert(d.make()) }
        }
        for var d in b.groups ?? [] {
            d.updatedAt = now
            if let g = group(d.id) { d.apply(to: g) } else { context.insert(d.make()) }
        }
        for var d in b.groupBills ?? [] {
            d.updatedAt = now
            if let x = groupBill(d.id) { d.apply(to: x) } else { context.insert(d.make()) }
        }
        commit()
    }

    func backup() -> BackupFile {
        BackupFile(exportedAt: Date.now.epochMs,
                   transactions: fetch(Entry.self, #Predicate { $0.deletedAt == nil }).map(EntryDTO.init),
                   categories: activeCategories.map(CategoryDTO.init),
                   budgets: fetch(Budget.self, #Predicate { $0.deletedAt == nil }).map(BudgetDTO.init),
                   settings: SettingsDTO(settings),
                   accounts: activeAccounts.map(AccountDTO.init),
                   recurring: fetch(RecurringRule.self, #Predicate { $0.deletedAt == nil }).map(RecurringRuleDTO.init),
                   people: activePeople.map(PersonDTO.init),
                   groups: activeGroups.map(GroupDTO.init),
                   groupBills: fetch(GroupBill.self, #Predicate { $0.deletedAt == nil }).map(GroupBillDTO.init))
    }

    /// Deletes all entries and budgets and resets categories/settings.
    func eraseAll() {
        let now = Date.now
        for e in fetch(Entry.self, #Predicate { $0.deletedAt == nil }) { e.deletedAt = now; e.updatedAt = now }
        for b in fetch(Budget.self, #Predicate { $0.deletedAt == nil }) { b.deletedAt = now; b.updatedAt = now }
        for r in fetch(RecurringRule.self, #Predicate { $0.deletedAt == nil }) { r.deletedAt = now; r.updatedAt = now }
        for p in fetch(Person.self, #Predicate { $0.deletedAt == nil }) { p.deletedAt = now; p.updatedAt = now }
        for g in fetch(ExpenseGroup.self, #Predicate { $0.deletedAt == nil }) { g.deletedAt = now; g.updatedAt = now }
        for b in fetch(GroupBill.self, #Predicate { $0.deletedAt == nil }) { b.deletedAt = now; b.updatedAt = now }
        let defaults = Dictionary(uniqueKeysWithValues: Defaults.allCategories.map { ($0.id, ($0.order, $0)) })
        for c in fetch(ExpenseCategory.self) {
            if let (i, d) = defaults[c.id] {
                c.kind = d.kind; c.name = d.name; c.emoji = d.emoji; c.colorHex = d.color; c.order = i; c.deletedAt = nil
            } else { c.deletedAt = now }
            c.updatedAt = now
        }
        let s = settings
        s.cycleStartDay = 1; s.updatedAt = now
        commit()
    }

    /// Wipes everything on this device (forgot PIN).
    func resetLocal() {
        try? context.delete(model: Entry.self)
        try? context.delete(model: ExpenseCategory.self)
        try? context.delete(model: Budget.self)
        try? context.delete(model: Account.self)
        try? context.delete(model: AppSettings.self)
        try? context.delete(model: RecurringRule.self)
        try? context.delete(model: Person.self)
        try? context.delete(model: ExpenseGroup.self)
        try? context.delete(model: GroupBill.self)
        save()
        seedIfNeeded()
        // Photo icons no category uses any more (a converted category keeps its file for undo).
        CategoryIconStore.prune(keeping: Set(fetch(ExpenseCategory.self).compactMap(\.imageFile)))
    }
}
