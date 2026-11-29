import SwiftUI

/// One frame of the splash: the backdrop (opening on exit) with the lockup on top.
struct SplashFrame: View {
    let values: SplashValues

    var body: some View {
        ZStack {
            SplashBackdrop(opening: values.exit)
            SplashLockup(values: values)
        }
    }
}
