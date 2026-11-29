/// Everything needed to draw a category icon, so the editor can preview a
/// draft and rows can draw saved categories with the same view.
struct CategoryIconSpec: Equatable {
    var kind = CategoryIconKind.emoji
    var emoji = "✨"
    var symbolName: String?
    var imageFile: String?
    var monochrome = false
    var colorHex = "#9DB0C4"

    init(kind: CategoryIconKind = .emoji, emoji: String = "✨", symbolName: String? = nil, imageFile: String? = nil,
         monochrome: Bool = false, colorHex: String = "#9DB0C4") {
        self.kind = kind
        self.emoji = emoji
        self.symbolName = symbolName
        self.imageFile = imageFile
        self.monochrome = monochrome
        self.colorHex = colorHex
    }

    /// A saved category's icon; ✨ when there's no category.
    @MainActor
    init(_ category: ExpenseCategory?) {
        guard let category else { self.init(); return }
        self.init(kind: category.iconKind, emoji: category.emoji, symbolName: category.symbolName, imageFile: category.imageFile,
                  monochrome: category.monochrome, colorHex: category.colorHex)
    }
}
