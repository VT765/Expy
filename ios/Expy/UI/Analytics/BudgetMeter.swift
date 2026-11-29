import SwiftUI

/// Spent against the period's budget: "₹18,200 of ₹25,000", a bar coloured
/// by status, and a tick for how much of the period has gone, so being ahead
/// of pace shows before the budget runs out.
struct BudgetMeter: View {
    let budget: PeriodBudget

    private var fill: Color {
        switch budget.status {
        case .onTrack: Theme.highlight
        case .close: Theme.warning
        case .over: Theme.danger
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text("Budget").font(.app(13, .semibold)).foregroundStyle(Theme.ink)
                Spacer()
                Text("\(Fmt.money(budget.spent)) of \(Fmt.money(budget.limit))")
                    .font(.tFootnote).monospacedDigit().foregroundStyle(Theme.sub)
            }
            FractionBar(fraction: budget.used, color: fill, height: 10)
                .overlay(alignment: .leading) { paceTick }
            Label(status, systemImage: budget.status.icon)
                .font(.app(13, budget.status == .onTrack ? .regular : .semibold))
                .foregroundStyle(budget.status == .onTrack ? Theme.sub : fill)
            if let note = budget.note {
                Text(note).font(.app(12)).foregroundStyle(Theme.faint)
            }
        }
        .accessibilityElement(children: .combine)
    }

    /// Where spending "should" be by now if it were spread evenly.
    @ViewBuilder private var paceTick: some View {
        if let elapsed = budget.elapsed {
            GeometryReader { geo in
                Capsule().fill(Theme.ink)
                    .frame(width: 2, height: 16)
                    .offset(x: max(0, min(geo.size.width - 2, geo.size.width * elapsed - 1)), y: -3)
            }
            .accessibilityHidden(true)
        }
    }

    private var status: String {
        if budget.status == .over { return "Over by \(Fmt.money(-budget.remaining))" }
        var s = "\(Fmt.money(budget.remaining)) left"
        if let elapsed = budget.elapsed {
            let days = budget.perDay > 0 ? budget.limit / budget.perDay : 1
            let daysLeft = max(1, Int(((1 - elapsed) * days).rounded(.up)))
            s += " · \(Fmt.money((budget.remaining / Double(daysLeft)).rounded()))/day for \(daysLeft) \(daysLeft == 1 ? "day" : "days")"
            if budget.used > elapsed + 0.05 { s += " · ahead of pace" }
        }
        return s
    }
}
