import SwiftUI

/// The Ledger E mark from the app icon: an upright and three rounded bars,
/// with a mint coin resting at the end of the middle bar. Drawn in the icon's
/// own units (a 51 × 56 box) so each piece can animate on its own.
struct ExpyMark: View {
    var width = 96.0
    /// 0…1 growth of the upright (from the bottom) and of each bar (from the left).
    var stem = 1.0
    var bars = [1.0, 1.0, 1.0]
    /// The coin's height above its resting place, in icon units, and its opacity.
    var coinLift = 0.0
    var coin = 1.0
    var color = Color.white
    var coinColor = Theme.splashCoin

    private var u: Double { width / 51 }

    var body: some View {
        ZStack(alignment: .topLeading) {
            piece(x: 0, y: 0, w: 12, h: 56).scaleEffect(x: 1, y: stem, anchor: .bottom)
                .frame(width: width, height: 56 * u, alignment: .topLeading)
            ForEach(0..<3, id: \.self) { i in
                piece(x: 0, y: Double(i) * 22, w: i == 1 ? 30 : 46, h: 12)
                    .frame(width: width, height: 56 * u, alignment: .topLeading)
                    .scaleEffect(x: bars[i], y: 1, anchor: .leading)
            }
            Circle().fill(coinColor)
                .frame(width: 15 * u, height: 15 * u)
                .offset(x: 35.5 * u, y: (20.5 - coinLift) * u)
                .opacity(coin)
        }
        .frame(width: width, height: 56 * u, alignment: .topLeading)
        .accessibilityHidden(true)
    }

    private func piece(x: Double, y: Double, w: Double, h: Double) -> some View {
        RoundedRectangle(cornerRadius: 6 * u).fill(color)
            .frame(width: w * u, height: h * u)
            .offset(x: x * u, y: y * u)
    }
}
