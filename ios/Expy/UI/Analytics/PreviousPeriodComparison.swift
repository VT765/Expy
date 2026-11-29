import SwiftUI

/// "↗ 12% · ₹2,140 more than last month (₹17,800)", red when spending rose
/// and green when it fell, always with an arrow so it never relies on colour.
struct PreviousPeriodComparison: View {
    let now: Double
    let before: Double
    /// "last month", "last week"…
    let period: String

    var body: some View {
        if before > 0 {
            let delta = now - before
            let change = delta / before
            if abs(delta) < 1 {
                Label("Same as \(period)", systemImage: "equal")
                    .font(.app(13, .semibold)).foregroundStyle(Theme.sub)
            } else {
                let up = delta > 0
                Label {
                    Text("\(abs(change), format: .percent.precision(.fractionLength(0))) · \(Fmt.money(abs(delta))) \(up ? "more" : "less") than \(period)")
                        .font(.app(13, .semibold))
                    + Text(" (\(Fmt.money(before)))").font(.app(13)).foregroundStyle(Theme.sub)
                } icon: {
                    Image(systemName: up ? "arrow.up.right" : "arrow.down.right")
                }
                .font(.app(13, .semibold))
                .foregroundStyle(up ? Theme.danger : Theme.positive)
            }
        } else {
            Text(now > 0 ? "Nothing spent \(period)" : "No spending in this period")
                .font(.app(13)).foregroundStyle(Theme.sub)
        }
    }
}
