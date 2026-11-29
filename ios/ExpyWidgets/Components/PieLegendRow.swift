import SwiftUI

/// A dot in the slice's colour, the category name and its share ("Food 30%").
struct PieLegendRow: View {
    let name: String
    let share: Double
    let color: Color

    var body: some View {
        HStack(spacing: 5) {
            Circle().fill(color).frame(width: 7, height: 7)
            Text(name)
                .font(.app(11, .medium))
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
            Spacer(minLength: 2)
            Text(share, format: .percent.precision(.fractionLength(0)))
                .font(.app(11, .semibold))
                .monospacedDigit()
                .foregroundStyle(Theme.sub)
        }
    }
}
