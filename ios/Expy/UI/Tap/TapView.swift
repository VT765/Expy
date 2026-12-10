import SwiftData
import SwiftUI

/// Home: log an entry. The big amount (with the sum above it while one is
/// typed), Spent | Received | Transfer, the categories (or "To" accounts),
/// then the date with HDFC | BOB | Cash, Me | Others beside a small note
/// button (it opens the note card), the split panel when Others is picked,
/// and the calculator pad with Save built in. The pad takes whatever height
/// is left; nothing here raises the system keyboard over it.
struct TapView: View {
    @Query(filter: #Predicate<ExpenseCategory> { $0.deletedAt == nil }, sort: \ExpenseCategory.order)
    private var categories: [ExpenseCategory]
    @Query(filter: #Predicate<Account> { $0.deletedAt == nil }, sort: \Account.order) private var accounts: [Account]
    @AppStorage("lastAccount") private var accountId = Defaults.cashAccountId
    @AppStorage("lastCategory") private var categoryId = "cat_food"
    @AppStorage("lastCreditCategory") private var creditCategoryId = "inc_salary"
    @AppStorage("lastTransferTo") private var toAccountId = ""
    @State private var model = TapModel()
    @State private var editingNote = false
    @Environment(\.appRouter) private var router

    /// The tallest a pad key gets; keys shrink (down to 30 pt) when the
    /// split panel or Lent to needs the room.
    private let keyHeight = 76.0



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
        form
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

    private var canSave: Bool { model.canSave(from: selectedAccount, to: toAccount, lending: lending) }
    private var recentNotes: [String] { model.recentNotes(categoryId: model.isTransfer ? Defaults.transferCategoryId : selected?.id) }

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
            HStack(spacing: 10) {
                DateMenu(model: model)
                if !accounts.isEmpty {
                    AccountPicker(accounts: accounts, accountId: $accountId, selected: selectedAccount, isTransfer: model.isTransfer)
                }
            }
            .padding(.horizontal, Theme.gutter)
            .padding(.top, 12)
            HStack(spacing: 10) {
                if model.kind == .expense && !lending {
                    MeOthersToggle(forOthers: model.forOthers, set: model.setForOthers, expands: true)
                        .frame(minHeight: 44)
                        .transition(.opacity)
                } else {
                    Spacer(minLength: 0)
                }
                NoteButton(note: model.note, action: openNote)
                    .frame(maxWidth: model.note.isEmpty ? nil : 170)
            }
            .padding(.horizontal, Theme.gutter)
            .padding(.top, 6)
            if let suggestion {
                HStack {
                    Spacer(minLength: 0)
                    SuggestedCategoryChip(category: suggestion, action: acceptSuggestion)
                }
                .padding(.horizontal, Theme.gutter)
                .transition(.opacity.combined(with: .scale(scale: 0.9)))
            }
            if lending {
                LentToField(personId: $model.lentTo, role: personRole ?? .lent)
                    .padding(.horizontal, Theme.gutter)
                    .padding(.top, 8)
                    .transition(.move(edge: .top).combined(with: .opacity))
            } else if model.showsOthersAmount {
                SplitPanel(model: model)
                    .padding(.top, 4)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
            Spacer(minLength: 8)
            // The pad claims the leftover height first, up to its tallest keys.
            CalcPad(model: model, keyHeight: keyHeight, canSave: canSave, save: save)
                .padding(.horizontal, Theme.gutter)
                .padding(.bottom, 8)
                .layoutPriority(1)
        }
        .sheet(isPresented: $editingNote) {
            NoteCard(model: model, recentNotes: recentNotes, suggestion: suggestion, acceptSuggestion: acceptSuggestion)
        }
        .animation(.snappy(duration: 0.25), value: model.showsOthersAmount)
        .animation(.snappy(duration: 0.25), value: lending)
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

    /// Points the calculator pad back at the amount.
    private func dismissKeyboard() {
        model.padTarget = nil
    }

    private func openNote() {
        dismissKeyboard()
        editingNote = true
    }

    private func openInsights() {
        dismissKeyboard()
        router?.tab = .analytics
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
