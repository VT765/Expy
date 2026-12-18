import SwiftUI

/// Categories as a four-column grid of tiles, icon over name.
struct BankCategoryGrid: View {
    let categories: [ExpenseCategory]
    @Binding var selectedId: String

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 4)

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Category").font(.app(15, .semibold)).foregroundStyle(Theme.sub)
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(categories) { c in
                    let selected = c.id == selectedId
                    Button {
                        Haptics.selection()
                        selectedId = c.id
                    } label: {
                        VStack(spacing: 6) {
                            CategoryIcon(category: c, size: 22)
                            Text(c.name).font(.app(11.5, .medium)).lineLimit(1).minimumScaleFactor(0.8)
                        }
                        .frame(maxWidth: .infinity, minHeight: 68)
                        .foregroundStyle(selected ? Theme.category(c.colorHex) : Theme.ink)
                        .background(RoundedRectangle(cornerRadius: 16)
                            .fill(selected ? Color(hex: c.colorHex).opacity(0.16) : Theme.card))
                        .overlay(RoundedRectangle(cornerRadius: 16)
                            .strokeBorder(selected ? Theme.category(c.colorHex) : .clear, lineWidth: 1.5))
                    }
                    .buttonStyle(PressableStyle())
                    .accessibilityLabel(c.name)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
        }
    }
}
