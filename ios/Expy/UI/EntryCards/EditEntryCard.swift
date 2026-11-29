import SwiftData
import SwiftUI

/// The large edit card (opened by swiping a transaction right): rupee
/// amount, debit/credit/transfer, Me | Others, category (or From and To
/// accounts for a transfer), account, date, note.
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
    @State private var categoryId = ""
    @State private var date = Date.now
    @State private var note = ""
    @State private var accountId: String?
    @State private var toAccountId: String?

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
                    if kind == .expense {
                        Picker("Spent for", selection: $forOthers) {
                            Text("Me").tag(false)
                            Text("Others").tag(true)
                        }
                        .pickerStyle(.segmented)
                        if forOthers {
                            PersonMenuField(personId: $personId)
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
                        ScrollView(.horizontal) {
                            HStack(spacing: 10) {
                                ForEach(shownCategories) { c in
                                    CategoryChip(category: c, selected: c.id == categoryId) { categoryId = c.id }
                                }
                            }
                        }
                        .scrollIndicators(.hidden)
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
            }
            .scrollDismissesKeyboard(.interactively)
            HStack(spacing: 12) {
                PrimaryButton(title: "Delete", role: .destructive, action: delete).frame(width: 120)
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

    private func load() {
        amount = entry.amount
        kind = entry.kind
        forOthers = entry.forOthers
        personId = entry.personId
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
        let e = entry
        DataStore.shared.deleteEntry(e)
        ToastCenter.shared.show("Entry deleted", action: ("Undo", { DataStore.shared.restoreEntry(e) }))
        close()
    }

    private func save() {
        guard let amount, amount > 0 else {
            ToastCenter.shared.error("Enter an amount greater than 0")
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
        DataStore.shared.updateEntry(entry, kind: kind, amount: amount, categoryId: category,
                                     note: note, date: date, accountId: accountId, toAccountId: toAccountId,
                                     forOthers: kind == .expense && forOthers,
                                     personId: .some(kind == .expense && forOthers ? personId : entry.isSettlement ? entry.personId : nil))
        ToastCenter.shared.show("Changes saved")
        close()
    }
}
