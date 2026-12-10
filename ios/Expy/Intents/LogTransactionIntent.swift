import AppIntents
import SwiftData

/// Shortcut flow (Siri, Action button, Back Tap), the same steps as Home:
/// Credit/Debit → Amount (a sum like 250+120 works) → Account → Category →
/// who it was for → Note. For a debit it asks Me or Others; Others asks
/// who (one at a time) and how to split, like Home's split panel. Lent and
/// borrowed money asks for the person. The date is Today unless the
/// shortcut sets Yesterday. Each missing value is asked for, in order.
struct LogTransactionIntent: AppIntent {
    static var title: LocalizedStringResource = "Log Transaction"
    static var description = IntentDescription("Log a debit or credit to Expy: amount (sums work, like 250+120), account, category, who it was for and how it's split, and an optional note.")
    static var openAppWhenRun = false

    @Parameter(title: "Type") var kind: EntryKind?
    @Parameter(title: "Amount", description: "A number or a sum, like 250+120.") var amount: String?
    @Parameter(title: "Account") var account: AccountEntity?
    @Parameter(title: "Category") var category: CategoryEntity?
    @Parameter(title: "For") var forWhom: SpentFor?
    @Parameter(title: "People") var people: [PersonEntity]?
    @Parameter(title: "Split") var split: SplitChoice?
    @Parameter(title: "Note") var note: String?
    @Parameter(title: "Date", default: .today) var day: EntryDay

    /// Asked repeatedly: one person at a time, then each custom share.
    @Parameter(title: "Person") var person: PersonEntity?
    @Parameter(title: "Share") var share: String?

    static var parameterSummary: some ParameterSummary {
        Summary("Log \(\.$kind) of \(\.$amount) from \(\.$account) in \(\.$category)") {
            \.$forWhom
            \.$people
            \.$split
            \.$note
            \.$day
        }
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        var kind = self.kind
        if kind == nil { kind = try await $kind.requestDisambiguation(among: [.debit, .credit], dialog: "Credit or debit?") }
        let isCredit = kind == .credit
        let txKind: TransactionKind = isCredit ? .credit : .expense

        var typed = self.amount
        if typed == nil { typed = try await $amount.requestValue(isCredit ? "How much came in? (250+120 works)" : "How much did you spend? (250+120 works)") }
        guard let amount = typed.flatMap(ShortcutAmount.value) else { throw IntentError.invalidAmount }

        var account = self.account
        if account == nil {
            let accounts = try await AccountQuery().suggestedEntities()
            account = accounts.count <= 1
                ? accounts.first
                : try await $account.requestDisambiguation(among: accounts, dialog: isCredit ? "Credited to?" : "Debited from?")
        }

        var category = self.category
        if category == nil {
            let categories = CategoryQuery().entities(for: txKind)
            category = try await $category.requestDisambiguation(among: categories, dialog: "Choose a category")
        }
        guard let category else { throw IntentError.invalidAmount }

        // Lent / borrowed / paid back: money between you and one person.
        let role = PersonRole(kind: txKind, categoryId: category.id)
        var borrower: PersonEntity?
        if let role {
            borrower = self.people?.first(where: \.isPerson)
            if borrower == nil {
                let everyone = try await PersonQuery().suggestedEntities()
                guard !everyone.isEmpty else { throw IntentError.noPeople }
                borrower = try await $person.requestDisambiguation(among: everyone, dialog: "\(role.label)?")
            }
        }

        // Me or Others, then who and how it's split (debits only).
        var shares: [DataStore.Share] = []
        if role == nil && !isCredit {
            var whom = self.forWhom
            if whom == nil { whom = try await $forWhom.requestDisambiguation(among: [.me, .others], dialog: "Who was it for?") }
            if whom == .others {
                let picked = try await pickPeople()
                let ids: [String?] = picked.isEmpty ? [nil] : picked.map(\.id)
                var mode = self.split
                if mode == nil {
                    mode = try await $split.requestDisambiguation(among: [.allTheirs, .equally, .custom], dialog: "How is it split?")
                }
                shares = try await makeShares(total: amount, ids: ids, names: picked.map(\.name), mode: mode ?? .allTheirs)
                if let error = OthersSplit.error(total: amount, shares: shares.map(\.amount), people: shares.map(\.personId)) {
                    throw IntentError.badSplit(error)
                }
            }
        }

        var note = self.note ?? ""
        if self.note == nil {
            let typed = try await $note.requestValue("Add a note (type - to skip)")
            note = ["-", ".", "skip", "no"].contains(typed.trimmingCharacters(in: .whitespaces).lowercased()) ? "" : typed
        }

        let store = DataStore.shared
        let date = day.date
        var text: String
        if !shares.isEmpty {
            _ = store.addSplit(kind: txKind, total: amount, shares: shares, categoryId: category.id, note: note,
                               date: date, accountId: account?.id)
            let parts = OthersSplit.split(total: amount, shares: shares.map(\.amount))
            let names = shares.map { $0.personId.flatMap(store.person)?.name ?? "Others" }
            let theirs = zip(names, parts.shares).map { "\($0) \(Fmt.money($1))" }
            text = "Saved \(Fmt.money(amount)) · \(category.name) · "
                + ((parts.mine > 0 ? ["Me \(Fmt.money(parts.mine))"] : []) + theirs).joined(separator: ", ")
        } else {
            let e = store.addEntry(kind: txKind, amount: amount, categoryId: category.id, note: note, date: date,
                                   accountId: account?.id, personId: borrower?.id)
            text = "Saved \(isCredit ? "+" : "")\(Fmt.money(e.amount)) · \(category.name)"
            if let role, let borrower { text += " · \(role.title(borrower.name))" }
        }
        if day == .yesterday { text += " · yesterday" }
        if let a = account.flatMap({ store.account($0.id) }) {
            let entries = store.fetch(Entry.self, #Predicate { $0.deletedAt == nil })
            text += " · \(a.name) \(Fmt.money(DataStore.balance(of: a, entries: entries)))"
        }
        return .result(value: text, dialog: "\(text)")
    }

    /// The people set on the shortcut, or asked one at a time until
    /// "That's everyone". None picked means others in general.
    @MainActor
    private func pickPeople() async throws -> [PersonEntity] {
        if let people = self.people { return people.filter(\.isPerson) }
        let everyone = try await PersonQuery().suggestedEntities()
        guard !everyone.isEmpty else { return [] }
        var picked: [PersonEntity] = []
        while picked.count < 15 {
            let left = everyone.filter { p in !picked.contains { $0.id == p.id } }
            let options = (picked.isEmpty ? [PersonEntity.others] : [PersonEntity.done]) + left
            let choice = try await $person.requestDisambiguation(among: options,
                                                                 dialog: picked.isEmpty ? "Who was it for?" : "Anyone else?")
            guard choice.isPerson else { break }
            picked.append(choice)
            if left.count == 1 { break }
        }
        return picked
    }

    /// Each person's share. All theirs: they share the whole amount evenly.
    /// Equally: everyone, me included, pays the same. Custom: asks each
    /// person's share; whatever's left of the total is mine.
    @MainActor
    private func makeShares(total: Double, ids: [String?], names: [String], mode: SplitChoice) async throws -> [DataStore.Share] {
        switch mode {
        case .allTheirs:
            if ids.count == 1 { return [DataStore.Share(personId: ids[0], amount: nil)] }
            let each = OthersSplit.theirShare(total: total, people: ids.count)
            return ids.map { DataStore.Share(personId: $0, amount: each) }
        case .equally:
            let each = OthersSplit.equalShare(total: total, people: ids.count)
            return ids.map { DataStore.Share(personId: $0, amount: each) }
        case .custom:
            var result: [DataStore.Share] = []
            for (i, id) in ids.enumerated() {
                let name = names.indices.contains(i) ? names[i] : "others"
                let typed = try await $share.requestValue("\(name)'s share of \(Fmt.money(total))?")
                guard let v = ShortcutAmount.value(typed) else { throw IntentError.invalidAmount }
                result.append(DataStore.Share(personId: id, amount: v))
            }
            return result
        }
    }
}
