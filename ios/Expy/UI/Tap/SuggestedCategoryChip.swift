import SwiftUI

/// "🍔 Food?" beside the note: the guessed category, one tap to use it.
struct SuggestedCategoryChip: View {
    let category: ExpenseCategory
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                CategoryIcon(category: category, size: 16)
                Text("\(category.name)?").font(.app(12, .semibold)).lineLimit(1)
            }
            .foregroundStyle(Theme.sub)
            .padding(.horizontal, 10).frame(minHeight: 28)
            .overlay(Capsule().strokeBorder(Theme.well, lineWidth: 1))
            .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .frame(minHeight: 44)
        .accessibilityLabel("Suggested category \(category.name)")
        .accessibilityHint("Selects this category")
    }
}
