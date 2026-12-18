/// Everything the splash animates, driven by one keyframe timeline.
struct SplashValues {
    var stem = 0.0
    var bar1 = 0.0
    var bar2 = 0.0
    var bar3 = 0.0
    /// The coin's height above the middle bar, in icon units (drops to 0, then bounces).
    var coinLift = 80.0
    var coin = 0.0
    var words = 0.0
    /// The lockup lifting away (0…1), just before the backdrop opens.
    var leave = 0.0
    /// The backdrop opening onto the app (0…1).
    var exit = 0.0
}
