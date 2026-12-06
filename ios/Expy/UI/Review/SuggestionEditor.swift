import SwiftData
import SwiftUI

/// Adjust a suggestion before adding it: debit/credit, amount, Me | Others
/// (with each person's share, like Tap; "+" adds more people), category
/// (most-used first), account, date and note. Add and Dismiss both offer Undo.
struct SuggestionEditor: View {
    @State var suggestion: Suggestion
    @Query(filter: #Predicate<ExpenseCategory> { $0.deletedAt == nil }, sort: \ExpenseCategory.order)
    private var categories: [ExpenseCategory]
    @Query(filter: #Predicate<Account> { $0.deletedAt == nil }, sort: \Account.order) private var accounts: [Account]
    @Environment(\.dismiss) private var dismiss
    @State private var amountText = ""
    @State private var forOthers = false
    @State private var personId: String?
    @State private var othersText = ""
    /// More people in the split, beyond the first.
    @State private var extraShares: [ShareLine] = []
    /// Entries per category over the last 60 days, read once when the editor opens.
    @State private var usage: [String: Int] = [:]
    @FocusState private var othersFocused: Bool

    private var amount: Double { AmountInput.value(amountText) }
    private var isExpense: Bool { suggestion.kind == .expense }
    private var shownCategories: [ExpenseCategory] {
        CategoryOrder.byUsage(categories.filter { $0.isCredit == !isExpense }, counts: usage)
    }
    private var shares: [DataStore.Share] {
        [DataStore.Share(personId: personId, amount: othersText.isEmpty ? nil : AmountInput.value(othersText))]
            + extraShares.map { DataStore.Share(personId: $0.personId, amount: $0.text.isEmpty ? nil : AmountInput.value($0.text)) }
    }

    private var othersError: String? {
        guard isExpense, forOthers, !lending else { return nil }
        return OthersSplit.error(total: amount, shares: shares.map(\.amount), people: shares.map(\.personId))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if suggestion.possibleDuplicate {
                        Label("Looks like an entry you already have", systemImage: "exclamationmark.triangle.fill")
                            .font(.tFootnote.weight(.semibold)).foregroundStyle(Theme.warning)
                    }
                    Pills(options: [(TransactionKind.expense, "Debit"), (.credit, "Credit")], selection: $suggestion.kind)
                    HStack(spacing: 8) {
                        Text("₹").font(.app(22, .bold)).foregroundStyle(Theme.sub).padding(.leading, 16)
                            .accessibilityHidden(true)
                        TextField("Amount", text: $amountText)
                            .keyboardType(.decimalPad)
                            .font(.app(22, .bold))
                            .monospacedDigit()
                            .padding(.trailing, 16).frame(minHeight: 48)
                            .accessibilityLabel("Amount in rupees")
                    }
                    .background(RoundedRectangle(cornerRadius: 14).fill(Theme.raised))
                    if lending {
                        LentToField(personId: $personId, role: personRole ?? .lent)
                            .transition(.opacity)
                    } else if isExpense {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("Spent for").font(.tBody).foregroundStyle(Theme.sub)
                                Spacer()
                                MeOthersToggle(forOthers: forOthers, set: setForOthers)
                            }
                            if forOthers {
                                OthersShareField(total: amount, text: $othersText, focused: $othersFocused, personId: $personId,
                                                 extra: $extraShares)
                                    .transition(.move(edge: .top).combined(with: .opacity))
                            }
                        }
                    }
                    CategoryChipsRow(categories: shownCategories, selectedId: suggestion.categoryId, select: selectCategory)
                        .padding(.horizontal, -Theme.gutter)
                    AccountMenuField(title: suggestion.last4.map { "Account (ends \($0))" } ?? "Account",
                                     selection: $suggestion.accountId, accounts: accounts, allowsNone: true)
                    DatePicker("Date & time", selection: $suggestion.date).tint(Theme.highlight).font(.tBody)
                    TitledGroup(title: "Note") {
                        TextField("Add a note", text: $suggestion.note).fieldStyle()
                    }
                    if suggestion.last4 != nil {
                        Text("Expy will remember this account for messages about ·\(suggestion.last4 ?? "").")
                            .font(.tFootnote).foregroundStyle(Theme.sub)
                    }
                }
                .padding(Theme.gutter)
                .animation(.snappy(duration: 0.25), value: forOthers)
                .animation(.snappy(duration: 0.25), value: lending)
                .animation(.snappy(duration: 0.25), value: suggestion.kind)
            }
            .scrollDismissesKeyboard(.interactively)
            .safeAreaInset(edge: .bottom) {
                HStack(spacing: 12) {
                    PrimaryButton(title: "Dismiss", role: .destructive, action: remove).frame(width: 130)
                    PrimaryButton(title: "Add entry", action: add)
                        .disabled(amount <= 0 || (lending ? personId == nil : othersError != nil))
                }
                .padding(.horizontal, Theme.gutter).padding(.bottom, 8)
            }
            .navigationTitle("Review entry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel", action: cancel).tint(Theme.sub) } }
        }
        .presentationBackground(Theme.card)
        .onAppear(perform: load)
        .onChange(of: suggestion.kind) { _, _ in kindChanged() }
        .onChange(of: amountText) { _, new in
            let clean = AmountInput.sanitized(new)
            if clean != new { amountText = clean }
        }
    }

    /// "Lent money" or "Borrowed money" is picked: ask who instead of Me | Others.
    private var personRole: PersonRole? { PersonRole(kind: suggestion.kind, categoryId: suggestion.categoryId) }
    private var lending: Bool { personRole != nil }

    private func load() {
        amountText = AmountInput.trimmed(suggestion.amount)
        forOthers = suggestion.isForOthers
        othersText = suggestion.othersAmount.map(AmountInput.trimmed) ?? ""
        personId = suggestion.personId
        extraShares = (suggestion.extraShares ?? []).map { ShareLine(personId: $0.personId, text: AmountInput.trimmed($0.amount)) }
        usage = DataStore.shared.categoryUsage(days: 60)
    }

    private func setForOthers(_ value: Bool) {
        Haptics.selection()
        forOthers = value
        if !value {
            othersText = ""
            personId = nil
            extraShares = []
            othersFocused = false
        }
    }

    private func selectCategory(_ id: String) { suggestion.categoryId = id }

    /// Credits can't be for others, and need a credit category.
    private func kindChanged() {
        if !isExpense { setForOthers(false) }
        guard !shownCategories.contains(where: { $0.id == suggestion.categoryId }) else { return }
        suggestion.categoryId = shownCategories.first?.id ?? Defaults.fallbackCategoryId(for: suggestion.kind)
    }

    private func cancel() { dismiss() }

    private func remove() {
        ReviewInbox.shared.dismiss(suggestion)
        Haptics.soft()
        ReviewToast.dismissed(suggestion)
        dismiss()
    }

    private func add() {
        var s = suggestion
        s.amount = amount
        s.forOthers = isExpense && forOthers && !lending ? true : nil
        s.othersAmount = s.forOthers == true && !othersText.isEmpty ? AmountInput.value(othersText) : nil
        s.personId = s.forOthers == true || lending ? personId : nil
        s.extraShares = s.forOthers == true && !extraShares.isEmpty
            ? extraShares.map { Suggestion.ExtraShare(personId: $0.personId, amount: AmountInput.value($0.text)) } : nil
        s.note = s.note.trimmingCharacters(in: .whitespaces)
        let entries = ReviewInbox.shared.accept(s)
        Haptics.success()
        ReviewToast.added(s, entries: entries, categoryName: categories.first { $0.id == s.categoryId }?.name)
        dismiss()
    }
}
