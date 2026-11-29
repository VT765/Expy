import SwiftUI

/// Small widget: one cycle figure (average per day or projected total).
struct PaceCard: View {
    let title: String
    let icon: String
    let value: Double
    let caption: String
    var color = Theme.ink

    var body: some View {
        WidgetCard(title: title, icon: icon, tone: .amber) {
            BigNumber(value: value, size: 22, color: color)
            Spacer(minLength: 0)
            Text(caption).font(.app(12)).foregroundStyle(Theme.sub)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
