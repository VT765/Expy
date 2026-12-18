import SwiftData
import SwiftUI

/// Change a bank message before logging it. A coloured band holds the
/// amount and Spent/Received; below it a category grid, then the details
/// (account, when, note), who it was for (lent money, or split equally
/// with people), and Save. "Don't log this" sets it aside.
struct BankEntrySheet: View {
    @State var suggestion: Suggestion
    @Environment(\.dismiss) private var dismiss
    @Query(filter: #Predicate<ExpenseCategory> { $0.deletedAt == nil }, sort: \ExpenseCategory.order)
    private var categories: [ExpenseCategory]
    @Query(filter: #Predicate<Account> { $0.deletedAt == nil }, sort: \Account.order) private var accounts: [Account]
    @Query(filter: #Predicate<Person> { $0.deletedAt == nil }, sort: \Person.order) private var people: [Person]
    @State private var amountText = ""
    /// People this expense is split with, equally, you included.
    @State private var splitWith: [String] = []
    @FocusState private var amountFocused: Bool

    private var amount: Double { AmountInput.value(amountText) }
    private var isExpense: Bool { suggestion.kind == .expense }
    private var role: PersonRole? { PersonRole(kind: suggestion.kind, categoryId: suggestion.categoryId) }
    private var shown: [ExpenseCategory] { categories.filter { $0.isCredit == !isExpense } }
    private var canSave: Bool { amount > 0 && (role == nil || suggestion.personId != nil) }

    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                BankAmountBand(kind: $suggestion.kind, amountText: $amountText, focused: $amountFocused,
                               source: source, duplicate: suggestion.possibleDuplicate)
                VStack(alignment: .leading, spacing: 22) {
                    BankCategoryGrid(categories: shown, selectedId: $suggestion.categoryId)
                    details
                    if let role {
                        BankPersonPicker(title: whoTitle(role),
                                         people: people, selection: $suggestion.personId)
                    } else if isExpense, !people.isEmpty {
                        BankSplitPicker(people: people, selected: $splitWith, total: amount)
                    }
                }
                .padding(.horizontal, Theme.gutter)
            }
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Theme.canvas)
        .safeAreaInset(edge: .bottom) { actions }
        .presentationDragIndicator(.visible)
        .presentationBackground(Theme.canvas)
        .onAppear { amountText = AmountInput.trimmed(suggestion.amount) }
        .onChange(of: suggestion.kind) { kindChanged() }
    }

    private var source: String {
        let bank = [suggestion.bank, suggestion.last4.map { "••\($0)" }].compactMap { $0 }.joined(separator: " ")
        return bank.isEmpty ? "From a bank message" : "From \(bank)"
    }

    private var details: some View {
        VStack(spacing: 0) {
            BankDetailRow(symbol: "creditcard", title: "Account") {
                Picker("Account", selection: $suggestion.accountId) {
                    Text("None").tag(String?.none)
                    ForEach(accounts) { Text($0.name).tag(Optional($0.id)) }
                }
                .labelsHidden().tint(Theme.ink)
            }
            Divider().overlay(Theme.edge.opacity(0.08)).padding(.leading, 52)
            BankDetailRow(symbol: "calendar", title: "When") {
                DatePicker("When", selection: $suggestion.date).labelsHidden()
            }
            Divider().overlay(Theme.edge.opacity(0.08)).padding(.leading, 52)
            BankDetailRow(symbol: "text.alignleft", title: "Note") {
                TextField("Add a note", text: $suggestion.note)
                    .multilineTextAlignment(.trailing)
                    .font(.app(15))
                    .submitLabel(.done)
            }
        }
        .background(RoundedRectangle(cornerRadius: 20).fill(Theme.card))
    }

    private var actions: some View {
        VStack(spacing: 6) {
            Button(action: save) {
                Text(canSave ? "Save \(Fmt.money(amount))" : role != nil && suggestion.personId == nil ? "Choose who first" : "Enter an amount")
                    .font(.app(17, .semibold))
                    .frame(maxWidth: .infinity, minHeight: 54)
                    .background(Capsule().fill(canSave ? Theme.accent : Theme.raised))
                    .foregroundStyle(canSave ? Theme.onAccent : Theme.faint)
            }
            .buttonStyle(PressableStyle())
            .disabled(!canSave)
            Button("Don't log this", action: skip)
                .font(.app(14, .semibold))
                .foregroundStyle(Theme.danger)
                .frame(minHeight: 40)
        }
        .padding(.horizontal, Theme.gutter).padding(.top, 10)
        .background(Theme.canvas)
    }

    private func whoTitle(_ role: PersonRole) -> String {
        switch role {
        case .lent: "Lent to"
        case .borrowed: "Borrowed from"
        case .paidBack: "Paid back to"
        }
    }

    /// A category of the other kind won't fit: take the first that does.
    private func kindChanged() {
        if !isExpense { splitWith = [] }
        guard !shown.contains(where: { $0.id == suggestion.categoryId }) else { return }
        suggestion.categoryId = shown.first?.id ?? Defaults.fallbackCategoryId(for: suggestion.kind)
    }

    private func skip() {
        ReviewInbox.shared.dismiss(suggestion)
        Haptics.soft()
        ReviewToast.dismissed(suggestion)
        dismiss()
    }

    private func save() {
        var s = suggestion
        s.amount = amount
        s.note = s.note.trimmingCharacters(in: .whitespaces)
        if role == nil { s.personId = nil }
        let split = isExpense && role == nil ? splitWith : []
        if let first = split.first {
            let each = OthersSplit.equalShare(total: amount, people: split.count)
            s.forOthers = true
            s.personId = first
            s.othersAmount = each
            s.extraShares = split.count > 1 ? split.dropFirst().map { Suggestion.ExtraShare(personId: $0, amount: each) } : nil
        } else {
            s.forOthers = nil
            s.othersAmount = nil
            s.extraShares = nil
        }
        let entries = ReviewInbox.shared.accept(s)
        Haptics.success()
        ReviewToast.added(s, entries: entries, categoryName: categories.first { $0.id == s.categoryId }?.name)
        dismiss()
    }
}
