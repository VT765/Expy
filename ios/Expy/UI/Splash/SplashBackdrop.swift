import SwiftUI

/// The splash's brand-coloured backdrop (the same colour as the launch
/// screen, so there's no flash). On exit a circle opens from the centre,
/// revealing the app underneath like an iris.
struct SplashBackdrop: View {
    /// 0 = solid, 1 = fully open.
    let opening: Double

    var body: some View {
        Theme.splashBackground
            .mask {
                Rectangle()
                    .overlay {
                        // Starts as a point and grows past the screen's corners.
                        Circle()
                            .frame(width: 100, height: 100)
                            .scaleEffect(max(0.001, opening * 22))
                            .blendMode(.destinationOut)
                    }
                    .compositingGroup()
            }
            .ignoresSafeArea()
    }
}
