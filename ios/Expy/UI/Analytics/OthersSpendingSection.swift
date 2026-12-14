import SwiftUI

/// 5 · Spent on others this period (not companies): the total, then a bar
/// per person. Tap one for their page.
struct OthersSpendingSection: View {
    let lines: [MoneyLines.Spent]
    let open: (String) -> Void

    private var total: Double { lines.reduce(0) { $0 + $1.total } }

    var body: some View {
        AnalyticsCard(title: "Spent on others") {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text(Fmt.money(total)).font(.app(24, .semibold)).monospacedDigit().contentTransition(.numericText())
                Text(lines.isEmpty ? "nothing this period" : lines.count == 1 ? "for 1 person" : "for \(lines.count) people")
                    .font(.app(13)).foregroundStyle(Theme.sub)
            }
            .accessibilityElement(children: .combine)
            let largest = lines.first?.total ?? 1
            ForEach(lines) { l in
                Button { if !l.id.isEmpty { open(l.id) } } label: {
                    VStack(spacing: 6) {
                        HStack {
                            Text(l.name).font(.app(14, .medium)).foregroundStyle(Theme.ink)
                            Spacer()
                            Text(Fmt.money(l.total)).font(.app(14, .semibold)).monospacedDigit().foregroundStyle(Theme.ink)
                        }
                        GeometryReader { g in
                            Capsule().fill(Theme.raised)
                                .overlay(alignment: .leading) {
                                    Capsule().fill(Theme.ink.opacity(0.85))
                                        .frame(width: max(6, g.size.width * l.total / max(largest, 1)))
                                }
                        }
                        .frame(height: 7)
                    }
                    .padding(.top, 12)
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .disabled(l.id.isEmpty)
                .accessibilityElement(children: .combine)
            }
        }
    }
}
