import SwiftUI

/// A category's icon at a given size: emoji, SF Symbol or photo, optionally
/// in greyscale. Decorative; the row around it carries the label.
struct CategoryIcon: View {
    let spec: CategoryIconSpec
    var size = 20.0

    init(spec: CategoryIconSpec, size: Double = 20) {
        self.spec = spec
        self.size = size
    }

    init(category: ExpenseCategory?, size: Double = 20) {
        self.init(spec: CategoryIconSpec(category), size: size)
    }

    var body: some View {
        Group {
            switch spec.kind {
            case .symbol:
                Image(systemName: spec.symbolName ?? "questionmark")
                    .font(.system(size: size * 0.82, weight: .semibold))
                    .foregroundStyle(spec.monochrome ? Theme.ink : Theme.category(spec.colorHex))
            case .image:
                if let file = spec.imageFile, let image = CategoryIconStore.image(file) {
                    Image(decorative: image, scale: 1)
                        .resizable()
                        .scaledToFill()
                        .frame(width: size, height: size)
                        .clipShape(.rect(cornerRadius: size * 0.28))
                } else {
                    Text(spec.emoji).font(.system(size: size * 0.9))
                }
            case .emoji:
                Text(spec.emoji).font(.system(size: size * 0.9))
            }
        }
        .frame(width: size, height: size)
        .grayscale(spec.monochrome ? 1 : 0)
        .accessibilityHidden(true)
    }
}
