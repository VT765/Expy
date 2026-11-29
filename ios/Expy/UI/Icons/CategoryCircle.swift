import SwiftUI

/// A category icon on a tinted circle (rows, cards). Photo icons fill the circle.
struct CategoryCircle: View {
    let spec: CategoryIconSpec
    var size = 46.0

    init(spec: CategoryIconSpec, size: Double = 46) {
        self.spec = spec
        self.size = size
    }

    init(category: ExpenseCategory?, size: Double = 46) {
        self.init(spec: CategoryIconSpec(category), size: size)
    }

    var body: some View {
        Group {
            if spec.kind == .image, spec.imageFile != nil {
                CategoryIcon(spec: spec, size: size).clipShape(.circle)
            } else {
                CategoryIcon(spec: spec, size: size * 0.55)
                    .frame(width: size, height: size)
                    .background(Circle().fill(spec.monochrome ? Theme.raised : Color(hex: spec.colorHex).tint()))
            }
        }
        .accessibilityHidden(true)
    }
}
