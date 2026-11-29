import SwiftUI

/// Mark + wordmark for one frame of the splash timeline, in the icon's
/// colours on a plain backdrop; `leave` lifts and fades the lockup just
/// before the backdrop opens.
struct SplashLockup: View {
    let values: SplashValues

    var body: some View {
        VStack(spacing: 28) {
            ExpyMark(width: 112, stem: values.stem, bars: [values.bar1, values.bar2, values.bar3], line: values.line,
                     color: Theme.splashMark, lineColor: Theme.splashLine)
            VStack(spacing: 6) {
                Text("Expy").font(.app(30, .bold)).tracking(0.5)
                Text("Every rupee, one tap away.").font(.app(14)).opacity(0.9)
            }
            .foregroundStyle(Theme.splashMark)
            .opacity(values.words)
            .offset(y: (1 - values.words) * 8)
        }
        .compositingGroup() // fade as one image, so overlapping strokes don't show seams
        // Gone before the iris opens, so it never smudges over the app.
        .scaleEffect(1 + values.leave * 0.18)
        .opacity(1 - values.leave)
        .blur(radius: values.leave * 6)
    }
}
