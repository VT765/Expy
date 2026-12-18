import SwiftUI

/// Mark + wordmark for one frame of the splash timeline, in the icon's
/// colours; `leave` lifts and fades the lockup just before the backdrop opens.
struct SplashLockup: View {
    let values: SplashValues

    var body: some View {
        VStack(spacing: 26) {
            ExpyMark(width: 92, stem: values.stem, bars: [values.bar1, values.bar2, values.bar3],
                     coinLift: values.coinLift, coin: values.coin, color: Theme.splashMark)
            VStack(spacing: 6) {
                Text("Expy").font(.app(40, .bold)).tracking(-0.6)
                Text("Every rupee, logged.").font(.app(15)).opacity(0.75)
            }
            .foregroundStyle(Theme.splashMark)
            .opacity(values.words)
            .offset(y: (1 - values.words) * 14)
        }
        .compositingGroup() // fade as one image, so overlapping pieces don't show seams
        .offset(y: -24 * values.leave)
        .scaleEffect(1 - 0.06 * values.leave)
        .opacity(1 - values.leave)
    }
}
