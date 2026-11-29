import SwiftUI

/// Daily average and projected month-end, side by side.
struct PaceRow: View {
    let snapshot: InsightsSnapshot

    var body: some View {
        HStack(spacing: 12) {
            PaceCard(title: "Daily average", icon: "calendar", value: snapshot.avgPerDay,
                     caption: "Over \(snapshot.daysElapsed) \(snapshot.daysElapsed == 1 ? "day" : "days") of this cycle")
            PaceCard(title: "Month-end", icon: "chart.line.uptrend.xyaxis", value: snapshot.projected,
                     caption: projectedCaption, color: projectedOver ? Theme.danger : Theme.ink)
        }
    }

    private var projectedOver: Bool { snapshot.monthlyBudget.map { snapshot.projected > $0 } ?? false }

    private var projectedCaption: String {
        guard snapshot.cycleSpent > 0 else { return "No spending this cycle yet" }
        guard let budget = snapshot.monthlyBudget else { return "If you keep this pace" }
        return projectedOver ? "\(Fmt.money(snapshot.projected - budget)) over budget at this pace" : "Within your \(Fmt.money(budget)) budget"
    }
}
