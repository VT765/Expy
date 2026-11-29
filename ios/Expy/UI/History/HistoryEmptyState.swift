import SwiftUI

/// Native empty states for "no entries" and "no matches".
struct HistoryEmptyState: View {
    let filtering: Bool
    /// An earlier period (reached with ‹) that has no entries.
    var pastPeriod = false
    let clear: () -> Void

    var body: some View {
        VStack {
            if filtering {
                ContentUnavailableView {
                    Label("No matches", systemImage: "magnifyingglass")
                } description: {
                    Text("Nothing fits this view in this range.")
                } actions: {
                    Button("Clear filters", action: clear).buttonStyle(.bordered).tint(Theme.highlight)
                }
            } else if pastPeriod {
                ContentUnavailableView("Nothing in this period", systemImage: "calendar",
                                       description: Text("No entries were logged then."))
            } else {
                ContentUnavailableView("Nothing here yet", systemImage: "list.bullet.rectangle",
                                       description: Text("Log your first expense from the Tap tab."))
            }
        }
        .frame(maxHeight: .infinity)
    }
}
