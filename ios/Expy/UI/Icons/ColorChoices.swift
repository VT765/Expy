import SwiftUI

/// The category colour swatches.
struct ColorChoices: View {
    @Binding var selection: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(text: "Color")
            FlowLayout(spacing: 10) {
                ForEach(Defaults.categoryColors, id: \.self) { c in
                    Button { pick(c) } label: {
                        Circle().fill(Color(hex: c)).frame(width: 32, height: 32)
                            .overlay(Circle().stroke(Color(hex: c), lineWidth: 2).padding(-4).opacity(c == selection ? 1 : 0))
                            .frame(width: 44, height: 44)
                    }
                    .accessibilityLabel("Color \(c)")
                    .accessibilityAddTraits(c == selection ? .isSelected : [])
                }
            }
        }
    }

    private func pick(_ c: String) {
        selection = c
        Haptics.selection()
    }
}
