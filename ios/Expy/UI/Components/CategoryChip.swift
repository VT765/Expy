import SwiftUI

/// Emoji + name pill. Selected: tinted fill, 2pt border and label in the
/// category colour (darkened in light mode so the label stays readable).
struct CategoryChip: View {
    let category: ExpenseCategory
    let selected: Bool
    var action: () -> Void

    var body: some View {
        let color = Theme.category(category.colorHex)
        Button(action: choose) {
            HStack(spacing: 8) {
                CategoryIcon(category: category, size: 18)
                Text(category.name).font(.app(13, .semibold)).lineLimit(1)
            }
            .padding(.leading, 16).padding(.trailing, 18)
            .frame(minHeight: 44)
            .foregroundStyle(selected ? color : Theme.faint)
            .background(Capsule().fill(selected ? Color(hex: category.colorHex).opacity(0.14) : Theme.raised))
            .overlay(Capsule().strokeBorder(selected ? color : .clear, lineWidth: 2))
        }
        .buttonStyle(PressableStyle())
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func choose() {
        Haptics.selection()
        action()
    }
}
