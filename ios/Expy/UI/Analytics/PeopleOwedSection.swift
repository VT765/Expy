import SwiftUI

/// 3 · Owed to you (green) and You owe (red), then each person in their
/// colour. Tap one for their history and Settle up.
struct PeopleOwedSection: View {
    let lines: [MoneyLines.Owed]
    let open: (String) -> Void

    private var owedToYou: Double { lines.reduce(0) { $0 + max(0, $1.owed) } }
    private var youOwe: Double { lines.reduce(0) { $0 + max(0, -$1.owed) } }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(text: "People").accessibilityAddTraits(.isHeader)
            HStack(spacing: 8) {
                total("Owed to you", owedToYou, icon: "arrow.down.left", color: Theme.positive)
                total("You owe", youOwe, icon: "arrow.up.right", color: Theme.danger)
            }
            if !lines.isEmpty {
                VStack(spacing: 0) {
                    ForEach(lines) { p in
                        Button { open(p.id) } label: { row(p) }
                            .buttonStyle(RowPressStyle())
                        if p.id != lines.last?.id {
                            Rectangle().fill(Theme.well).frame(height: 0.5).padding(.leading, 64)
                        }
                    }
                }
                .background(RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous).fill(Theme.card))
                .clipShape(.rect(cornerRadius: Theme.cardRadius))
            } else {
                Text("You're all square with everyone.").font(.app(14)).foregroundStyle(Theme.sub).padding(.leading, 4)
            }
        }
        .padding(.top, 28)
    }

    private func total(_ title: String, _ value: Double, icon: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Label(title, systemImage: icon).font(.app(12.5, .semibold))
            Text(Fmt.money(value)).font(.app(24, .semibold)).monospacedDigit()
                .lineLimit(1).minimumScaleFactor(0.6)
                .contentTransition(.numericText())
        }
        .foregroundStyle(color)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(color.opacity(0.14)))
        .accessibilityElement(children: .combine)
    }

    private func row(_ p: MoneyLines.Owed) -> some View {
        let theyOwe = p.owed > 0
        let color = theyOwe ? Theme.positive : Theme.danger
        return HStack(spacing: 12) {
            PersonAvatar(name: p.name)
            Text(p.name).font(.app(15.5, .medium)).foregroundStyle(Theme.ink)
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 1) {
                Text(Fmt.money(abs(p.owed))).font(.app(16, .semibold)).monospacedDigit()
                Text(theyOwe ? "owes you" : "you owe").font(.app(11, .medium))
            }
            .foregroundStyle(color)
            Image(systemName: "chevron.right").font(.app(12, .semibold)).foregroundStyle(Theme.faint).accessibilityHidden(true)
        }
        .padding(.horizontal, 16)
        .frame(minHeight: 58)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(PeopleLedger.summary(name: p.name, owed: p.owed))
    }
}
