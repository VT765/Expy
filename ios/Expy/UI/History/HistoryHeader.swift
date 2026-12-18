import SwiftUI

/// "History" title, with search and the filters dropdown on the right.
struct HistoryHeader: View {
    @Binding var searching: Bool
    @Binding var filters: HistoryFilters
    @Binding var grouping: String
    let accounts: [Account]
    let categories: [ExpenseCategory]
    let showFilters: () -> Void
    let endSearch: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            Text("History").font(.app(30, .bold)).accessibilityAddTraits(.isHeader)
            Spacer(minLength: 8)
            Button(searching ? "Close search" : "Search", systemImage: searching ? "xmark" : "magnifyingglass", action: toggleSearch)
                .labelStyle(.iconOnly)
                .font(.app(20, .medium))
                .contentTransition(.symbolEffect(.replace))
                .frame(width: 44, height: 44)
            HistoryFilterMenu(filters: $filters, grouping: $grouping, accounts: accounts, categories: categories, showMore: showFilters)
        }
        .foregroundStyle(Theme.ink)
        .padding(.leading, Theme.gutter)
        .padding(.trailing, Theme.gutter - 8)
        .padding(.top, 12)
    }

    private func toggleSearch() {
        withAnimation(.snappy) { searching.toggle() }
        if !searching { endSearch() }
    }
}
