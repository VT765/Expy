import Foundation
import Observation
import SwiftUI

/// State and actions for the Tap (quick add) screen.
@MainActor
@Observable
final class TapModel {
    enum DateMode { case today, yesterday, pick }

    var amount = ""
    /// What was typed on the calculator pad ("250+120"); `amount` holds its total.
    private(set) var expression = ""
    var dateMode = DateMode.today
    var pickedDay = Date.now
    var note = ""
    var kind = TransactionKind.expense
    /// Me (false) or Others (true); resets to Me after every save. Going
    /// back to Me clears the amount for others.
    private(set) var forOthers = false {
        didSet { if !forOthers { clearSplit() } }
    }
    /// With Others: how the amount is shared (all theirs, equal, or typed).
    var splitMode = SplitMode.all
    /// Which share the calculator pad types into; nil = the amount itself.
    /// 0 is `othersAmount`, 1… are `extraShares`.
    /// My own share in a Custom split (what I keep), typed like the others.
    var mineShare = ""
    var padTarget: Int? { didSet { freshShare = padTarget != nil } }
    /// The picked share hasn't been typed in yet: the first key replaces it.
    @ObservationIgnored var freshShare = false
    /// With Others: who the share is for (nil = others in general).
    var personId: String?
    /// With Lent money / Borrowed money: who you lent to or borrowed from (required).
    var lentTo: String?
    /// With Others: how much of `amount` was spent on others, as typed.
    /// Empty means all of it.
    var othersAmount = ""
    /// With Others: more people to split with, beyond `personId`.
    var extraShares: [ShareLine] = []
    /// Others was chosen because the note names a relation, not by a tap.
    private(set) var othersAuto = false
    @ObservationIgnored private var forWhomTouched = false
    /// Category guessed from the note, if any.
    private(set) var prediction: CategoryPrediction?
    /// A category chip was tapped for this entry: guesses then only suggest.
    private(set) var categoryPicked = false
    private(set) var savePulse = false
    private(set) var justSaved = false
    private(set) var savedCount = 0

    @ObservationIgnored private var notesCache: (key: String, notes: [String])?
    @ObservationIgnored private var usageCache: (key: Int, counts: [String: Int])?

    var value: Double { AmountInput.value(amount) }
    var othersValue: Double { AmountInput.value(othersAmount) }

    /// Whether the amount-for-others field shows (an expense marked Others).
    var showsOthersAmount: Bool { kind == .expense && forOthers }

    /// Why the amount for others can't be saved, if it can't: it must be
    /// above zero and no more than the whole amount.
    var othersAmountError: String? {
        guard showsOthersAmount else { return nil }
        return OthersSplit.error(total: value, shares: shares.map(\.amount), people: shares.map(\.personId))
    }

    /// Each person's share as typed: the first person, then any extra ones.
    var shares: [DataStore.Share] {
        [DataStore.Share(personId: personId, amount: othersAmount.isEmpty ? nil : othersValue)]
            + extraShares.map { DataStore.Share(personId: $0.personId, amount: $0.text.isEmpty ? nil : AmountInput.value($0.text)) }
    }

    /// My part and others' part of `total`, in exact paise. Nil `others`
    /// (or all of it) means the whole amount was for others.
    static func split(total: Double, others: Double?) -> (mine: Double, others: Double) {
        OthersSplit.split(total: total, others: others)
    }

    /// Keeps the amount within the input rules after the keyboard or a paste changes it.
    func amountEdited() {
        let clean = AmountInput.sanitized(amount)
        if clean != amount { amount = clean }
    }

    /// Same input rules for the amount for others.
    func othersAmountEdited() {
        let clean = AmountInput.sanitized(othersAmount)
        if clean != othersAmount { othersAmount = clean }
    }

    /// Debit / Credit / Transfer changed: only debits can be for others.
    func kindChanged() {
        if kind != .expense { clearSplit() }
        updatePrediction()
    }

    func useNote(_ text: String) {
        Haptics.selection()
        note = text
    }

    /// The Me · Others pill. A tap always wins over the note's auto-switch.
    func setForOthers(_ value: Bool) {
        guard value != forOthers else { return }
        Haptics.selection()
        forOthers = value
        othersAuto = false
        forWhomTouched = true
    }

    func markCategoryPicked() { categoryPicked = true }

    /// Re-guesses the category for the current note and kind.
    func updatePrediction() {
        let p = CategoryLearning.shared.predict(note, kind: kind)
        if p != prediction { prediction = p }
    }

    /// Updates the category guess, and switches to Others when the note names
    /// a relation (bhai, mummy…) unless the pill was tapped.
    func noteChanged() {
        updatePrediction()
        guard !forWhomTouched else { return }
        let relation = RelationWords.matches(note)
        guard relation != forOthers else { return }
        forOthers = relation
        othersAuto = relation
    }

    /// Recent distinct notes for a category; refetched after each save.
    func recentNotes(categoryId: String?) -> [String] {
        guard let categoryId else { return [] }
        let key = "\(categoryId)#\(savedCount)"
        if let cache = notesCache, cache.key == key { return cache.notes }
        let notes = DataStore.shared.recentNotes(categoryId: categoryId)
        notesCache = (key, notes)
        return notes
    }

    /// Categories with the most entries over the last 60 days first, the
    /// rest in their usual order. Worked out again only after a save or
    /// undo, so chips never jump around mid-entry.
    func byUsage(_ categories: [ExpenseCategory]) -> [ExpenseCategory] {
        if usageCache?.key != savedCount { usageCache = (savedCount, DataStore.shared.categoryUsage(days: 60)) }
        return CategoryOrder.byUsage(categories, counts: usageCache?.counts ?? [:])
    }

    func entryDate(now: Date = .now) -> Date {
        switch dateMode {
        case .today: now
        case .yesterday: Calendar.current.date(byAdding: .day, value: -1, to: now) ?? now
        case .pick: AmountInput.withCurrentTime(pickedDay, now: now)
        }
    }

    var credit: Bool { kind == .credit }
    var isTransfer: Bool { kind == .transfer }

    /// Whether Save can run: an amount, a valid amount for others (if any),
    /// someone to have lent it to (when lending), and for transfers two
    /// different accounts.
    func canSave(from: Account?, to: Account?, lending: Bool = false) -> Bool {
        guard value > 0 else { return false }
        if lending { return !isTransfer && lentTo != nil }
        guard othersAmountError == nil else { return false }
        return !isTransfer || (from != nil && to != nil && from?.id != to?.id)
    }

    /// Saves the entry, shows feedback, then resets the form.
    func save(category: ExpenseCategory, account: Account?, toAccount: Account?) {
        let role = isTransfer ? nil : PersonRole(kind: kind, categoryId: category.id)
        let lending = role != nil
        guard canSave(from: account, to: toAccount, lending: lending) else { return }
        // Picked something other than the guess: learn it with extra weight.
        if let p = prediction, !isTransfer, p.categoryId != category.id, p.confidence >= CategoryPrediction.suggest {
            CategoryLearning.shared.recordCorrection(note: note, categoryId: category.id)
        }
        let categoryId = isTransfer ? Defaults.transferCategoryId : category.id
        let date = entryDate()
        // Shares for others: each saved as its own Others entry beside my part,
        // same category, note, date and account, linked by a split id, so each
        // counts where it belongs.
        let splitting = showsOthersAmount && !lending
        let shares = shares
        let borrower = lending ? lentTo.flatMap(DataStore.shared.person) : nil
        let saved: [Entry] = splitting
            ? DataStore.shared.addSplit(kind: kind, total: value, shares: shares, categoryId: categoryId, note: note,
                                        date: date, accountId: account?.id)
            : [DataStore.shared.addEntry(kind: kind, amount: value, categoryId: categoryId, note: note,
                                         date: date, accountId: account?.id, toAccountId: toAccount?.id, personId: borrower?.id)]
        let names = shares.map { $0.personId.flatMap(DataStore.shared.person)?.name ?? "others" }
        let mine = splitting ? OthersSplit.split(total: value, shares: shares.map(\.amount)).mine : 0
        savedCount += 1
        Haptics.success()
        // "₹80 · Food", with Undo (like deleting in History).
        let message: String
        if let borrower, let role {
            message = role == .borrowed ? "Borrowed \(Fmt.money(value)) from \(borrower.name)"
                : role == .paidBack ? "Paid \(borrower.name) back \(Fmt.money(value))"
                : "Lent \(Fmt.money(value)) to \(borrower.name)"
        } else if isTransfer, let account, let toAccount {
            message = "\(Fmt.money(value)) · \(account.name) → \(toAccount.name)"
        } else {
            message = "\(credit ? "+" : "")\(Fmt.money(value)) · \(category.name)"
                + (!splitting ? "" : names.count > 1 ? " · split with \(names.count) people"
                   : mine > 0 ? " · \(Fmt.money(value - mine)) for \(names[0])" : " · for \(names[0])")
        }
        ToastCenter.shared.show(message, action: ("Undo", { [weak self] in self?.undo(saved) }))

        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { justSaved = true }
        withAnimation(.easeOut(duration: 0.18)) {
            savePulse = true
        } completion: {
            self.resetForm()
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { self.savePulse = false }
        }
        Task {
            try? await Task.sleep(for: .seconds(1.1))
            withAnimation(.easeOut(duration: 0.2)) { justSaved = false }
        }
    }

    /// Takes back the entries a save just added (one, or two for a split).
    private func undo(_ entries: [Entry]) {
        entries.forEach(DataStore.shared.deleteEntry)
        savedCount += 1
        Haptics.soft()
    }

    /// A calculator pad key: digits, ".", "00", + − × ÷ or %. While a
    /// share is picked, digits go into that share instead (no sums there).
    func pressCalc(_ key: String) {
        if let i = padTarget {
            guard key.allSatisfy({ $0.isNumber || $0 == "." }) else { return }
            let start = freshShare ? "" : shareText(i)
            freshShare = false
            setShare(i, key.reduce(start) { AmountInput.press($0, String($1)) })
        } else {
            setExpression(AmountCalc.press(expression, key))
        }
    }

    func backspaceCalc() {
        if let i = padTarget {
            freshShare = false
            setShare(i, String(shareText(i).dropLast()))
        } else { setExpression(AmountCalc.backspace(expression)) }
    }

    func clearCalc() {
        if let i = padTarget { setShare(i, "") } else { setExpression("") }
    }

    /// Custom split: the shares set the amount, not the other way round.
    func setAmountFromShares(_ text: String) {
        expression = text
        amount = text
    }

    private func setExpression(_ e: String) {
        expression = e
        amount = AmountCalc.amount(e)
        refillSplit()
    }

    private func resetForm() {
        expression = ""
        splitMode = .all
        mineShare = ""
        padTarget = nil
        amount = ""
        note = ""
        kind = .expense
        forOthers = false
        othersAmount = ""
        personId = nil
        extraShares = []
        lentTo = nil
        othersAuto = false
        forWhomTouched = false
        prediction = nil
        categoryPicked = false
        dateMode = .today
    }

    /// Applies a URL prefill; returns the matched category id, if any.
    func apply(_ p: Prefill, categories: [ExpenseCategory]) -> String? {
        if let a = p.amount, a > 0 { setExpression(AmountInput.trimmed(a)) }
        if let k = p.kind { kind = k }
        if let n = p.note, !n.isEmpty { note = n }
        guard let c = p.category?.lowercased() else { return nil }
        return categories.first { $0.isCredit == credit && ($0.id == c || $0.name.lowercased() == c) }?.id
    }

    #if DEBUG
    func applyDemoState() {
        if let a = Demo.value("-demoAmount") { setExpression(a) }
        if Demo.has("-demoSaved") { justSaved = true }
        if Demo.has("-demoTransfer") { kind = .transfer }
        if Demo.has("-demoCredit") { kind = .credit }
        if Demo.has("-demoOthers") { forOthers = true }
        if let n = Demo.value("-demoNote") {
            note = n
        }
    }
    #endif
}
