import SwiftUI

/// Launch animation over the app (1.6 s), in the app icon's colours on the
/// launch screen's backdrop: the Ledger E's upright grows, its bars slide
/// out, a mint coin drops onto the middle bar and bounces (with a light
/// haptic), "Expy" rises in, then the lockup lifts away as the backdrop
/// opens from the centre onto the app.
/// Reduce Motion: the finished lockup, then a short fade. Tap to skip.
struct SplashView: View {
    let finish: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var started = false
    @State private var fadingOut = false
    @State private var landed = false

    static let duration = 1.6
    /// When the coin lands on the middle bar (a light tap of haptics).
    static let landing = 0.74

    /// Debug screenshots: `-splashAt 0.4` holds the frame at 0.4 s.
    private var frozen: Double? {
        #if DEBUG
        Demo.value("-splashAt").flatMap(Double.init)
        #else
        nil
        #endif
    }

    @KeyframesBuilder<SplashValues>
    static func keyframes() -> some Keyframes<SplashValues> {
        // The upright grows from the baseline…
        KeyframeTrack(\.stem) {
            LinearKeyframe(0, duration: 0.05)
            SpringKeyframe(1, duration: 0.3, spring: .snappy)
        }
        // …the bars slide out, 80 ms apart…
        KeyframeTrack(\.bar1) {
            LinearKeyframe(0, duration: 0.25)
            SpringKeyframe(1, duration: 0.28, spring: .snappy)
        }
        KeyframeTrack(\.bar2) {
            LinearKeyframe(0, duration: 0.33)
            SpringKeyframe(1, duration: 0.28, spring: .snappy)
        }
        KeyframeTrack(\.bar3) {
            LinearKeyframe(0, duration: 0.41)
            SpringKeyframe(1, duration: 0.28, spring: .snappy)
        }
        // …and the coin drops onto the middle bar with two small bounces.
        KeyframeTrack(\.coin) {
            LinearKeyframe(0, duration: 0.5)
            LinearKeyframe(1, duration: 0.05)
        }
        KeyframeTrack(\.coinLift) {
            LinearKeyframe(80, duration: 0.5)
            CubicKeyframe(0, duration: 0.24)
            CubicKeyframe(6, duration: 0.08)
            CubicKeyframe(0, duration: 0.08)
            CubicKeyframe(1.5, duration: 0.05)
            CubicKeyframe(0, duration: 0.05)
        }
        KeyframeTrack(\.words) {
            LinearKeyframe(0, duration: 0.62)
            CubicKeyframe(1, duration: 0.28)
        }
        // The lockup lifts away first…
        KeyframeTrack(\.leave) {
            LinearKeyframe(0, duration: 1.0)
            CubicKeyframe(1, duration: 0.25)
        }
        // …then the backdrop opens from the centre onto the app.
        KeyframeTrack(\.exit) {
            LinearKeyframe(0, duration: 1.15)
            CubicKeyframe(1, duration: 0.45)
        }
    }

    var body: some View {
        ZStack {
            if let frozen {
                SplashFrame(values: KeyframeTimeline(initialValue: SplashValues(), content: SplashView.keyframes).value(time: frozen))
            } else if reduceMotion {
                SplashFrame(values: SplashValues(stem: 1, bar1: 1, bar2: 1, bar3: 1, coinLift: 0, coin: 1, words: 1))
            } else {
                SplashFrame(values: SplashValues())
                    .keyframeAnimator(initialValue: SplashValues(), trigger: started) { _, v in
                        SplashFrame(values: v)
                    } keyframes: { _ in
                        SplashView.keyframes()
                    }
            }
        }
        .opacity(fadingOut ? 0 : 1)
        .contentShape(.rect)
        .onTapGesture(perform: skip)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Expy")
        .accessibilityAddTraits(.isImage)
        .sensoryFeedback(.impact(weight: .light), trigger: landed)
        .task { await run() }
    }


    private func run() async {
        guard frozen == nil else { return }
        started = true
        if reduceMotion {
            try? await Task.sleep(for: .seconds(0.6))
        } else {
            try? await Task.sleep(for: .seconds(Self.landing))
            landed = true
            try? await Task.sleep(for: .seconds(Self.duration - Self.landing))
        }
        if reduceMotion {
            withAnimation(.easeOut(duration: 0.25)) { fadingOut = true } completion: { finish() }
        } else {
            finish()
        }
    }

    private func skip() {
        withAnimation(.easeOut(duration: 0.2)) { fadingOut = true } completion: { finish() }
    }
}
