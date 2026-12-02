import SwiftData
import SwiftUI

/// Home: "How much?" and the big amount, Debit | Credit | Transfer, category
/// chips (or "To" accounts), dates, account + Me | Others (with the amount
/// for others once Others is picked), note, the number pad, then Save.
/// The amount is typed on the in-app pad, which is always there except
/// while the note (or amount for others) has the system keyboard up.
struct TapView: View {
    @Query(filter: #Predicate<ExpenseCategory> { $0.deletedAt == nil }, sort: \ExpenseCategory.order)
    private var categories: [ExpenseCategory]
    @Query(filter: #Predicate<Account> { $0.deletedAt == nil }, sort: \Account.order) private var accounts: [Account]
    @AppStorage("lastAccount") private var accountId = Defaults.cashAccountId
    @AppStorage("lastCategory") private var categoryId = "cat_food"
    @AppStorage("lastCreditCategory") private var creditCategoryId = "inc_salary"
    @AppStorage("lastTransferTo") private var toAccountId = ""
    @State private var model = TapModel()
    @FocusState private var noteFocused: Bool
    @FocusState private var othersFocused: Bool
    /// Empty space under the form, filled by the insights drawer's peek.
    @State private var freeSpace: CGFloat = 0
    /// Height of the page above the tab bar, to size the number pad's keys.
    @State private var pageHeight: CGFloat = 0
    /// Bumped by "Today: ₹X" to open the insights drawer fully.
    @State private var insightsRequest = 0

    /// The pad gives way to the system keyboard while a text field is typed in.
    private var showsPad: Bool { !noteFocused && !othersFocused }
    /// Keys as tall as the screen allows: 46 pt on most iPhones, smaller on
    /// short ones. When an extra row (amount for others, or Lent to) needs
    /// the room, the pad's keys shrink to fit instead of pushing the screen
    /// under the Dynamic Island and the tab bar.
    private var keyHeight: Double { pageHeight >= 700 ? 46 : pageHeight >= 620 ? 42 : 38 }



    /// "Lent money" or "Borrowed money" is picked: ask who instead of Me | Others.
    private var personRole: PersonRole? { model.isTransfer ? nil : PersonRole(kind: model.kind, categoryId: selected?.id) }
    private var lending: Bool { personRole != nil }

    /// Credit shows the credit categories; debit (and transfer) the expense ones.
    /// Most-used first (last 60 days).
    private var shownCategories: [ExpenseCategory] { model.byUsage(categories.filter { $0.isCredit == model.credit }) }
    private var selected: ExpenseCategory? {
        let id = model.credit ? creditCategoryId : categoryId
        return shownCategories.first { $0.id == id } ?? shownCategories.first
    }
    private var selectedAccount: Account? { accounts.first { $0.id == accountId } ?? accounts.first }
    /// The note's guessed category, offered as a chip when it isn't already selected.
    private var suggestion: ExpenseCategory? {
        guard let p = model.prediction, p.confidence >= CategoryPrediction.suggest, p.categoryId != selected?.id else { return nil }
        return shownCategories.first { $0.id == p.categoryId }
    }
    /// Transfer destination: the last one used, else the first other account.
    private var toAccount: Account? {
        let others = accounts.filter { $0.id != selectedAccount?.id }
        return others.first { $0.id == toAccountId } ?? others.first
    }

    var body: some View {
        VStack(spacing: 0) {
            form
                // Swipe up from the free space (where there's room), or tap "Today: ₹X", for insights.
                .overlay { InsightsDrawerHost(freeSpace: freeSpace, openRequest: insightsRequest) }
            // Rises above the system keyboard (keyboard avoidance), so Save is always one tap away.
            PrimaryButton(title: model.justSaved ? "Saved" : "Save", icon: model.justSaved ? "checkmark" : nil, action: save)
                .disabled(!model.canSave(from: selectedAccount, to: toAccount, lending: lending) && !model.justSaved)
                .allowsHitTesting(!model.justSaved)
                .padding(.horizontal, Theme.gutter)
                .padding(.vertical, 10)
        }
        .onGeometryChange(for: CGFloat.self, of: { $0.size.height }, action: { pageHeight = $0 })
        // Tapping empty space puts the system keyboard away, bringing the pad back.
        .background { Theme.canvas.ignoresSafeArea().onTapGesture(perform: dismissKeyboard) }
        // Everything has to fit above the keyboard: allow larger text, within reason.
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .onReceive(NotificationCenter.default.publisher(for: .prefillEntry)) { n in
            if let p = n.object as? Prefill { applyPrefill(p) }
        }
        .onAppear(perform: appeared)
        .onDisappear(perform: dismissKeyboard)
        .onChange(of: model.amount) { _, _ in model.amountEdited() }
        .onChange(of: model.note) { _, _ in model.noteChanged() }
        .onChange(of: model.othersAmount) { _, _ in model.othersAmountEdited() }
        .onChange(of: model.kind) { _, _ in model.kindChanged() }
        .onChange(of: model.prediction) { _, p in autoSelect(p) }
    }

    /// Everything above Save, with the free space at the bottom measured for the drawer.
    private var form: some View {
        VStack(spacing: 0) {
            AmountHeader(model: model, showPad: dismissKeyboard, openInsights: openInsights).frame(height: 128)
            KindPicker(kind: $model.kind, allowsTransfer: accounts.count > 1)
                .padding(.horizontal, Theme.gutter)
            Group {
                if model.isTransfer {
                    TransferTargetRow(accounts: accounts, fromId: selectedAccount?.id, selectedId: toAccount?.id, select: selectTarget)
                } else {
                    CategoryChipsRow(categories: shownCategories, selectedId: selected?.id, select: selectCategory)
                }
            }
            .padding(.top, 14)
            DatePillsRow(model: model).padding(.top, 10)
            HStack(spacing: 10) {
                if !accounts.isEmpty {
                    AccountMenu(accounts: accounts, accountId: $accountId, selected: selectedAccount, isTransfer: model.isTransfer)
                }
                Spacer(minLength: 0)
                if model.kind == .expense && !lending {
                    MeOthersToggle(forOthers: model.forOthers, set: model.setForOthers)
                        .transition(.opacity)
                }
            }
            .padding(.horizontal, Theme.gutter)
            .padding(.top, 6)
            if lending {
                LentToField(personId: $model.lentTo, role: personRole ?? .lent)
                    .padding(.horizontal, Theme.gutter)
                    .padding(.top, 8)
                    .transition(.move(edge: .top).combined(with: .opacity))
            } else if model.showsOthersAmount {
                OthersAmountField(model: model, focused: $othersFocused)
                    .padding(.top, 8)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
            NoteRow(model: model, recentNotes: model.recentNotes(categoryId: model.isTransfer ? Defaults.transferCategoryId : selected?.id),
                    suggestion: suggestion, acceptSuggestion: acceptSuggestion, focused: $noteFocused)
                .padding(.top, 10)
            if showsPad {
                AmountPad(model: model, keyHeight: keyHeight)
                    .padding(.horizontal, Theme.gutter)
                    .padding(.top, 4)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
            Spacer(minLength: 8)
                .onGeometryChange(for: CGFloat.self, of: { $0.size.height }, action: { freeSpace = $0 })
        }
        .animation(.snappy(duration: 0.25), value: model.showsOthersAmount)
        .animation(.snappy(duration: 0.25), value: lending)
        .animation(.snappy(duration: 0.25), value: showsPad)
        .onChange(of: model.showsOthersAmount) { _, shown in if !shown { othersFocused = false } }
    }

    /// A chip tap: from now on guesses only suggest.
    private func selectCategory(_ id: String) {
        model.markCategoryPicked()
        setCategory(id)
    }

    private func setCategory(_ id: String) {
        if model.credit { creditCategoryId = id } else { categoryId = id }
    }

    /// Picks a confident guess, unless you've chosen a category yourself.
    private func autoSelect(_ p: CategoryPrediction?) {
        guard let p, p.confidence >= CategoryPrediction.autoSelect, !model.categoryPicked,
              shownCategories.contains(where: { $0.id == p.categoryId }) else { return }
        withAnimation(.snappy) { setCategory(p.categoryId) }
    }

    private func acceptSuggestion() {
        guard let suggestion else { return }
        Haptics.selection()
        selectCategory(suggestion.id)
    }
    private func selectTarget(_ id: String) { toAccountId = id }

    private func save() {
        guard let selected else { return }
        let lent = lending
        model.save(category: selected, account: selectedAccount, toAccount: toAccount)
        // A loan or borrow is a one-off: go back to an everyday category so the
        // next entry isn't logged as one by mistake.
        if lent, let everyday = shownCategories.first(where: { !Defaults.isFallback($0.id) || $0.id == Defaults.otherCategoryId
                                                               || $0.id == Defaults.otherCreditCategoryId }) {
            withAnimation(.snappy) { setCategory(everyday.id) }
        }
    }

    private func applyPrefill(_ p: Prefill) {
        if let id = model.apply(p, categories: categories) { selectCategory(id) }
    }

    private func dismissKeyboard() {
        noteFocused = false
        othersFocused = false
    }

    private func openInsights() {
        dismissKeyboard()
        insightsRequest += 1
    }


    private func appeared() {
        if let p = Prefill.pending {
            applyPrefill(p)
            Prefill.pending = nil
        }
        #if DEBUG
        model.applyDemoState()
        if let c = Demo.value("-demoCategory") { setCategory(c) }
        #endif
    }
}
