import SwiftUI

/// The History view options and filters, tucked into one dropdown: group by
/// day or category, then type, for whom, accounts, categories, "More filters…"
/// (amount and dates) and "Clear filters".
/// A dot on the button shows when any filter is on.
struct HistoryFilterMenu: View {
    @Binding var filters: HistoryFilters
    /// "day" or "category".
    @Binding var grouping: String
    let accounts: [Account]
    let categories: [ExpenseCategory]
    let showMore: () -> Void

    var body: some View {
        Menu {
            Picker("Group by", selection: $grouping) {
                Label("By day", systemImage: "calendar").tag("day")
                Label("By category", systemImage: "square.grid.2x2").tag("category")
            }
            .pickerStyle(.inline)
            Divider()
            Picker("Type", selection: $filters.kind) {
                Text("All types").tag(TransactionKind?.none)
                Label("Debit", systemImage: "arrow.up.right").tag(TransactionKind?.some(.expense))
                Label("Credit", systemImage: "arrow.down.left").tag(TransactionKind?.some(.credit))
                Label("Transfer", systemImage: "arrow.left.arrow.right").tag(TransactionKind?.some(.transfer))
            }
            .pickerStyle(.menu)
            Picker("For", selection: $filters.forWhom) {
                Text("Everyone").tag(ForWhom?.none)
                Text("Me").tag(ForWhom?.some(.me))
                Text("Others").tag(ForWhom?.some(.others))
            }
            .pickerStyle(.menu)
            if !accounts.isEmpty {
                Menu {
                    ForEach(accounts) { a in
                        Toggle(isOn: $filters[account: a.id]) { Label(a.name, systemImage: a.symbol) }
                    }
                } label: {
                    Label(accountLabel, systemImage: "building.columns")
                }
            }
            Menu {
                ForEach(categories) { c in
                    Toggle("\(c.emoji) \(c.name)", isOn: $filters[category: c.id])
                }
            } label: {
                Label(categoryLabel, systemImage: "square.grid.2x2")
            }
            Divider()
            Button("More filters…", systemImage: "slider.horizontal.3", action: showMore)
            if filters.isActive {
                Button("Clear filters", systemImage: "xmark.circle", role: .destructive, action: clear)
            }
        } label: {
            Label("Filters", systemImage: filters.isActive ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
                .labelStyle(.iconOnly)
                .font(.app(22, .medium))
                .frame(width: 44, height: 44)
                .contentTransition(.symbolEffect(.replace))
        }
        .menuActionDismissBehavior(.disabled)
        .accessibilityValue([grouping == "day" ? "By day" : "By category", filters.isActive ? "filters on" : ""].filter { !$0.isEmpty }.joined(separator: ", "))
    }

    private var accountLabel: String {
        let picked = accounts.filter { filters.accountIds.contains($0.id) }
        if picked.isEmpty { return "All accounts" }
        return picked.count == 1 ? picked[0].name : "\(picked.count) accounts"
    }

    private var categoryLabel: String {
        let picked = categories.filter { filters.categoryIds.contains($0.id) }
        if picked.isEmpty { return "All categories" }
        return picked.count == 1 ? "\(picked[0].emoji) \(picked[0].name)" : "\(picked.count) categories"
    }

    private func clear() {
        let query = filters.query
        filters = HistoryFilters()
        filters.query = query // search has its own field and close button
    }
}
