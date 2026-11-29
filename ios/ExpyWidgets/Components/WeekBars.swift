import SwiftUI
import WidgetKit

/// Monday-to-Sunday bars: today in the highlight colour, earlier days muted,
/// days still to come as faint stubs. Each bar reads its day and amount.
struct WeekBars: View {
    let days: [Double]
    let todayIndex: Int
    var height = 64.0
    @Environment(\.widgetRenderingMode) private var mode

    private var top: Double { max(days.max() ?? 0, 1) }

    /// "M T W T F S S", Monday first, in the user's language.
    private static let letters: [String] = {
        let s = Calendar.current.veryShortStandaloneWeekdaySymbols
        return Array(s[1...] + s[..<1])
    }()

    private static let names: [String] = {
        let s = Calendar.current.standaloneWeekdaySymbols
        return Array(s[1...] + s[..<1])
    }()

    var body: some View {
        HStack(alignment: .bottom, spacing: 6) {
            ForEach(days.indices, id: \.self) { i in
                VStack(spacing: 4) {
                    // Narrow bars, so one big day reads as a bar rather than a blob.
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .fill(color(i))
                        .frame(width: 14, height: i > todayIndex ? 3 : max(3, height * days[i] / top))
                        .frame(height: height, alignment: .bottom)
                        .widgetAccentable(i == todayIndex)
                    Text(Self.letters[i])
                        .font(.app(11, i == todayIndex ? .bold : .regular))
                        .foregroundStyle(i == todayIndex ? Theme.ink : Theme.sub)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(i > todayIndex ? Self.names[i]
                                    : "\(Self.names[i])\(i == todayIndex ? ", today" : ""), \(Fmt.money(days[i]))")
            }
        }
    }

    private func color(_ i: Int) -> Color {
        if i == todayIndex { return Theme.highlight }
        if i > todayIndex { return mode == .fullColor ? Theme.well : Color.primary.opacity(0.2) }
        return mode == .fullColor ? Theme.chartMuted : Color.primary.opacity(0.45)
    }
}
