import SwiftUI

/// "Expenses" title with search (left) and the filters dropdown (right).
struct HistoryHeader: View {
    @Binding var searching: Bool
    @Binding var filters: HistoryFilters
    @Binding var grouping: String
    let accounts: [Account]
    let categories: [ExpenseCategory]
    let showFilters: () -> Void
    let endSearch: () -> Void

    var body: some View {
        ZStack {
            Text("Expenses").font(.tTitle).accessibilityAddTraits(.isHeader)
            HStack {
                Button(searching ? "Close search" : "Search", systemImage: searching ? "xmark" : "magnifyingglass", action: toggleSearch)
                    .labelStyle(.iconOnly)
                    .font(.app(20, .medium))
                    .contentTransition(.symbolEffect(.replace))
                    .frame(width: 44, height: 44)
                Spacer()
                HistoryFilterMenu(filters: $filters, grouping: $grouping, accounts: accounts, categories: categories, showMore: showFilters)
            }
            .foregroundStyle(Theme.ink)
        }
        .padding(.horizontal, Theme.gutter - 8)
        .frame(height: 56)
    }

    private func toggleSearch() {
        withAnimation(.snappy) { searching.toggle() }
        if !searching { endSearch() }
    }
}
