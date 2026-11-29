import SwiftUI

/// Progress ring against a budget, coloured by status; past 100% it closes
/// and the overflow shows as a second lap.
struct BudgetRing: View {
    let used: Double
    let status: BudgetStatus
    var lineWidth = 10.0

    var body: some View {
        ZStack {
            Circle().stroke(Theme.well, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: min(1, used))
                .stroke(status.color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
            if used > 1 {
                Circle()
                    .trim(from: 0, to: min(1, used - 1))
                    .stroke(status.color.opacity(0.55), style: StrokeStyle(lineWidth: lineWidth * 0.5, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .padding(lineWidth)
            }
        }
        .animation(.snappy, value: used)
        .accessibilityHidden(true)
    }
}
