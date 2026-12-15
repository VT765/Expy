import SwiftData
import SwiftUI

/// The large edit card (opened by swiping a transaction right): rupee
/// amount, debit/credit/transfer, Me | Others with the share for others,
/// category (or From and To accounts for a transfer), account, date, note.
/// A split is edited as one: the amount is the total, and the share field
/// holds each person's part. Lent / Borrowed money asks who instead of
/// Me | Others.
struct EditEntryCard: View {
    let entry: Entry
    let close: () -> Void
    @Query(filter: #Predicate<ExpenseCategory> { $0.deletedAt == nil }, sort: \ExpenseCategory.order)
    private var categories: [ExpenseCategory]
    @Query(filter: #Predicate<Account> { $0.deletedAt == nil }, sort: \Account.order) private var accounts: [Account]

    @State private var amount: Double?
    @State private var kind = TransactionKind.expense
    @State private var forOthers = false
    @State private var personId: String?
    /// Their share as typed; empty = all of it is for others.
    @State private var othersText = ""
    /// More people in the split, beyond the first.
    @State private var extraShares: [ShareLine] = []
    /// The entries being edited: every part of a split, or just `entry`.
    @State private var parts: [Entry] = []
    @FocusState private var othersFocused: Bool
    @State private var categoryId = ""
    @State private var date = Date.now
    @State private var note = ""
    @State private var accountId: String?
    @State private var toAccountId: String?
    @State private var confirmingDelete = false

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button("Cancel", action: cancel).foregroundStyle(Theme.sub).frame(minHeight: 44)
                Spacer()
                Text("Edit entry").font(.tHeadline)
                Spacer()
                Button("Save", action: save).font(.tBodySemibold).foregroundStyle(Theme.ink).frame(minHeight: 44)
            }
            .padding(.horizontal, 20).padding(.top, 8)
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HStack(spacing: 8) {
                        Text("₹").font(.app(22, .bold)).foregroundStyle(Theme.sub).padding(.leading, 16)
                        TextField("Amount", value: $amount, format: .number.precision(.fractionLength(0...2)))
                            .keyboardType(.decimalPad)
                            .font(.app(22, .bold))
                            .padding(.trailing, 16).frame(minHeight: 48)
                    }
                    .background(RoundedRectangle(cornerRadius: 14).fill(Theme.raised))
                    Picker("Type", selection: $kind) {
                        ForEach(kindOptions, id: \.0) { option in Text(option.1).tag(option.0) }
                    }
                    .pickerStyle(.segmented)
                    if let personRole {
                        LentToField(personId: $personId, role: personRole)
                            .transition(.opacity)
                    } else if kind == .expense {
                        Picker("Spent for", selection: $forOthers) {
                            Text("Me").tag(false)
                            Text("Others").tag(true)
                        }
                        .pickerStyle(.segmented)
                        if forOthers {
                            OthersShareField(total: amount ?? 0, text: $othersText, focused: $othersFocused, personId: $personId,
                                             extra: $extraShares)
                                .transition(.move(edge: .top).combined(with: .opacity))
                        }
                    }
                    if kind == .credit, entry.isSettlement, let name = entry.personId.flatMap(DataStore.shared.person)?.name {
                        Label("Paid back by \(name) · not counted as income", systemImage: "arrow.uturn.backward")
                            .font(.tFootnote).foregroundStyle(Theme.sub)
                    }
                    if kind == .transfer {
                        AccountMenuField(title: "From", selection: $accountId, accounts: accounts)
                        AccountMenuField(title: "To", selection: $toAccountId, accounts: accounts)
                    } else {
                        ScrollViewReader { proxy in
                            ScrollView(.horizontal) {
                                HStack(spacing: 10) {
                                    ForEach(shownCategories) { c in
                                        CategoryChip(category: c, selected: c.id == categoryId) { categoryId = c.id }
                                    }
                                }
                            }
                            .scrollIndicators(.hidden)
                            // Bring the entry's category into view, wherever it sits in the row.
                            .onAppear { DispatchQueue.main.async { proxy.scrollTo(categoryId, anchor: .center) } }
                        }
                        AccountMenuField(title: "Account", selection: $accountId, accounts: accounts, allowsNone: true)
                    }
                    DatePicker("Date & time", selection: $date).tint(Theme.highlight).font(.tBody)
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Note").font(.tFootnote).foregroundStyle(Theme.sub)
                        TextField("Add a note", text: $note).fieldStyle()
                    }
                }
                .padding(Theme.gutter)
                .animation(.snappy(duration: 0.25), value: forOthers)
                .animation(.snappy(duration: 0.25), value: isLent)
            }
            .scrollDismissesKeyboard(.interactively)
            HStack(spacing: 12) {
                PrimaryButton(title: "Delete", role: .destructive) { confirmingDelete = true }.frame(width: 120)
                    .confirmationDialog(parts.count > 1 ? "Delete the whole split?" : "Delete this entry?",
                                        isPresented: $confirmingDelete, titleVisibility: .visible) {
                        Button(parts.count > 1 ? "Delete Whole Split" : "Delete Entry", role: .destructive, action: delete)
                        Button("Cancel", role: .cancel) {}
                    } message: {
                        Text("You can undo right after.")
                    }
                PrimaryButton(title: "Save", action: save)
            }
            .padding(.horizontal, Theme.gutter).padding(.vertical, 12)
        }
        .frame(maxWidth: 520, maxHeight: .infinity)
        .background(RoundedRectangle(cornerRadius: 28).fill(Theme.card))
        .overlay(RoundedRectangle(cornerRadius: 28).strokeBorder(Theme.well, lineWidth: 1))
        .clipShape(.rect(cornerRadius: 28))
        .shadow(color: Theme.shadow.opacity(0.4), radius: 30, y: 12)
        .padding(.horizontal, 12)
        .padding(.vertical, 24)
        .onAppear(perform: load)
        .onChange(of: kind) { _, _ in matchCategoryToKind() }
    }

    /// Lent / Borrowed money: money between you and one person.
    private var personRole: PersonRole? { kind == .transfer ? nil : PersonRole(kind: kind, categoryId: categoryId) }
    private var isLent: Bool { personRole != nil }

    private var shares: [DataStore.Share] {
        [DataStore.Share(personId: personId, amount: othersText.isEmpty ? nil : AmountInput.value(othersText))]
            + extraShares.map { DataStore.Share(personId: $0.personId, amount: $0.text.isEmpty ? nil : AmountInput.value($0.text)) }
    }

    private var othersError: String? {
        guard kind == .expense, forOthers, !isLent else { return nil }
        return OthersSplit.error(total: amount ?? 0, shares: shares.map(\.amount), people: shares.map(\.personId))
    }

    private func load() {
        parts = DataStore.shared.splitParts(of: entry)
        let shares = parts.filter(\.forOthers)
        let theirs = shares.first
        amount = parts.map(\.amount).reduce(0, +)
        kind = entry.kind
        forOthers = theirs != nil
        // A split shows each part; a share that's all theirs leaves the field empty.
        othersText = parts.count > 1 ? AmountInput.trimmed(theirs?.amount ?? 0) : ""
        extraShares = shares.dropFirst().map { ShareLine(personId: $0.personId, text: AmountInput.trimmed($0.amount)) }
        personId = (theirs ?? entry).personId
        categoryId = entry.categoryId
        date = entry.date
        note = entry.note
        accountId = entry.accountId
        toAccountId = entry.toAccountId
    }

    private func cancel() { close() }

    /// Categories for the chosen kind, plus the entry's own if it's from the other list
    /// (older credits were logged with debit categories).
    private var shownCategories: [ExpenseCategory] {
        categories.filter { $0.isCredit == (kind == .credit) || ($0.id == entry.categoryId && kind == entry.kind) }
    }

    private func matchCategoryToKind() {
        guard kind != .transfer, !shownCategories.contains(where: { $0.id == categoryId }) else { return }
        categoryId = shownCategories.first?.id ?? Defaults.fallbackCategoryId(for: kind)
    }

    private var kindOptions: [(TransactionKind, String)] {
        [(.expense, "Debit"), (.credit, "Credit")] + (accounts.count > 1 || entry.isTransfer ? [(.transfer, "Transfer")] : [])
    }

    private func delete() {
        let removed = parts.isEmpty ? [entry] : parts
        DataStore.shared.deleteEntries(removed)
        ToastCenter.shared.show(removed.count > 1 ? "Split deleted" : "Entry deleted",
                                action: ("Undo", { DataStore.shared.restoreEntries(removed) }))
        close()
    }

    private func save() {
        guard let amount, amount > 0 else {
            ToastCenter.shared.error("Enter an amount greater than 0")
            return
        }
        if let othersError {
            ToastCenter.shared.error(othersError)
            return
        }
        if let personRole, personId == nil {
            ToastCenter.shared.error(personRole.prompt)
            return
        }
        if kind == .transfer && (accountId == nil || toAccountId == nil || accountId == toAccountId) {
            ToastCenter.shared.error("Pick two different accounts")
            return
        }
        // An entry that stops being a transfer needs a category again.
        let category = kind == .transfer ? Defaults.transferCategoryId
            : categoryId == Defaults.transferCategoryId ? Defaults.fallbackCategoryId(for: kind) : categoryId
        // Moving an entry to another category teaches the note guesser.
        if kind != .transfer, category != entry.categoryId, !note.trimmingCharacters(in: .whitespaces).isEmpty {
            CategoryLearning.shared.recordCorrection(note: note, categoryId: category)
        }
        let share = kind == .expense && forOthers && !isLent
        DataStore.shared.saveSplittable(parts.isEmpty ? [entry] : parts, kind: kind, total: amount, forOthers: share,
                                        shares: share ? shares : [],
                                        personId: isLent || entry.isSettlement ? personId : nil,
                                        categoryId: category, note: note, date: date,
                                        accountId: accountId, toAccountId: toAccountId)
        ToastCenter.shared.show("Changes saved")
        close()
    }
}
