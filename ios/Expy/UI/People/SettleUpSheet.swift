import SwiftData
import SwiftUI

/// Records money moving between you and a person: them paying you back
/// (starts at all they owe; a repayment, not income), you paying back what
/// you borrowed (starts at all you owe; not spending), you lending to them
/// (Lent money, not spending) or borrowing from them (Borrowed money, not
/// income). Each asks how much, which account and when.
struct SettleUpSheet: View {
    enum Mode { case settle, payBack, lend, borrow }

    let person: Person
    /// What they owe you; negative when you owe them.
    let owed: Double
    var mode = Mode.settle
    @Query(filter: #Predicate<Account> { $0.deletedAt == nil }, sort: \Account.order) private var accounts: [Account]
    @State private var amountText = ""
    @State private var accountId: String?
    @State private var date = Date.now
    @State private var note = ""
    @FocusState private var amountFocused: Bool
    @Environment(\.dismiss) private var dismiss

    private var amount: Double { AmountInput.value(amountText) }
    /// Money coming in to you (they repay, or you borrow).
    private var incoming: Bool { mode == .settle || mode == .borrow }
    /// Settling a balance: it starts at, and can't go past, what's owed.
    private var settling: Bool { mode == .settle || mode == .payBack }
    /// What's owed in the direction being settled.
    private var due: Double { mode == .payBack ? max(0, -owed) : max(0, owed) }
    private var error: String? {
        guard !amountText.isEmpty else { return nil }
        if amount <= 0 { return "Enter an amount above ₹0" }
        if settling, Money.paise(amount) > Money.paise(due) {
            return mode == .payBack ? "You owe \(person.name) \(Fmt.money(due)) at most" : "\(person.name) owes \(Fmt.money(due)) at most"
        }
        return nil
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 8) {
                            Text("₹").font(.app(22, .bold)).foregroundStyle(Theme.sub).padding(.leading, 16)
                                .accessibilityHidden(true)
                            TextField("Amount", text: $amountText)
                                .keyboardType(.decimalPad)
                                .focused($amountFocused)
                                .font(.app(22, .bold)).monospacedDigit()
                                .padding(.trailing, 16).frame(minHeight: 48)
                                .accessibilityLabel(amountLabel)
                        }
                        .background(RoundedRectangle(cornerRadius: 14).fill(Theme.raised))
                        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(error != nil ? Theme.danger : .clear, lineWidth: 1))
                        Text(error ?? caption)
                            .font(.app(12, error != nil ? .semibold : .regular))
                            .foregroundStyle(error != nil ? Theme.danger : Theme.sub)
                            .padding(.leading, 4)
                    }
                    AccountMenuField(title: incoming ? "Received in" : "Paid from", selection: $accountId, accounts: accounts,
                                     allowsNone: true)
                    DatePicker("Date", selection: $date, displayedComponents: .date).tint(Theme.highlight).font(.tBody)
                    TitledGroup(title: "Note") {
                        TextField("UPI, cash…", text: $note).fieldStyle()
                    }
                    Text(explanation)
                        .font(.tFootnote).foregroundStyle(Theme.sub)
                }
                .padding(Theme.gutter)
            }
            .scrollDismissesKeyboard(.interactively)
            .safeAreaInset(edge: .bottom) {
                PrimaryButton(title: buttonTitle, action: save)
                    .disabled(amount <= 0 || error != nil)
                    .padding(.horizontal, Theme.gutter).padding(.bottom, 8)
            }
            .navigationTitle(navTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() }.tint(Theme.sub) } }
        }
        .presentationDetents([.large])
        .presentationBackground(Theme.card)
        .onAppear {
            amountText = settling ? AmountInput.trimmed(due) : ""
            accountId = accounts.first?.id
            if !settling { amountFocused = true }
        }
        .onChange(of: amountText) { _, new in
            let clean = AmountInput.sanitized(new)
            if clean != new { amountText = clean }
        }
    }

    private var navTitle: String {
        switch mode {
        case .settle: "Settle up with \(person.name)"
        case .payBack: "Pay back \(person.name)"
        case .lend: "Lend to \(person.name)"
        case .borrow: "Borrow from \(person.name)"
        }
    }

    private var amountLabel: String {
        switch mode {
        case .settle: "Amount paid back to you, in rupees"
        case .payBack: "Amount you're paying back, in rupees"
        case .lend: "Amount lent, in rupees"
        case .borrow: "Amount borrowed, in rupees"
        }
    }

    private var explanation: String {
        switch mode {
        case .settle: "A repayment lowers what \(person.name) owes and adds to the account. It isn't counted as income."
        case .payBack: "Paying back lowers what you owe \(person.name) and comes out of the account. It isn't counted as spending."
        case .lend: "Lending adds to what \(person.name) owes and comes out of the account. It isn't counted as spending."
        case .borrow: "Borrowing adds to what you owe \(person.name) and goes into the account. It isn't counted as income."
        }
    }

    private var buttonTitle: String {
        guard amount > 0 else {
            switch mode {
            case .settle: return "Record repayment"
            case .payBack: return "Record payment"
            case .lend: return "Record loan"
            case .borrow: return "Record borrowing"
            }
        }
        switch mode {
        case .settle: return "Record \(Fmt.money(amount)) from \(person.name)"
        case .payBack: return "Pay \(person.name) \(Fmt.money(amount))"
        case .lend: return "Lend \(Fmt.money(amount)) to \(person.name)"
        case .borrow: return "Borrow \(Fmt.money(amount)) from \(person.name)"
        }
    }

    /// What the balance will be after saving.
    private var caption: String {
        let after = switch mode {
        case .settle, .borrow: owed - amount
        case .payBack, .lend: owed + amount
        }
        if settling, amount <= 0 || amount >= due - 0.004 {
            return mode == .payBack ? "Everything you owe \(person.name)" : "Everything \(person.name) owes"
        }
        guard amount > 0 else { return mode == .lend ? "How much you gave \(person.name)" : "How much \(person.name) gave you" }
        return PeopleLedger.summary(name: person.name, owed: after) + " after this"
    }

    private func save() {
        guard amount > 0, error == nil else { return }
        let when = AmountInput.withCurrentTime(date, now: .now)
        let store = DataStore.shared
        let e: Entry
        let message: String
        switch mode {
        case .settle:
            e = store.settleUp(person, amount: amount, accountId: accountId, date: when, note: note)
            message = "\(person.name) paid back \(Fmt.money(amount))"
        case .payBack:
            e = store.personMoney(person, kind: .expense, categoryId: Defaults.borrowedCategoryId, amount: amount,
                                  accountId: accountId, date: when, note: note)
            message = "Paid \(person.name) back \(Fmt.money(amount))"
        case .lend:
            e = store.personMoney(person, kind: .expense, categoryId: Defaults.lentCategoryId, amount: amount,
                                  accountId: accountId, date: when, note: note)
            message = "Lent \(Fmt.money(amount)) to \(person.name)"
        case .borrow:
            e = store.personMoney(person, kind: .credit, categoryId: Defaults.borrowedCategoryId, amount: amount,
                                  accountId: accountId, date: when, note: note)
            message = "Borrowed \(Fmt.money(amount)) from \(person.name)"
        }
        Haptics.success()
        ToastCenter.shared.show(message, action: ("Undo", { DataStore.shared.deleteEntry(e) }))
        dismiss()
    }
}

extension SettleUpSheet.Mode: Identifiable {
    var id: Self { self }
}
