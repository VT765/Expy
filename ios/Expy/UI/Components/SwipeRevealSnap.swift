import SwiftUI

/// Snaps a swipe row to one of three rests: Edit showing, closed, or Delete
/// showing. However far or fast the swipe, it stops at a button.
struct SwipeRevealSnap: ScrollTargetBehavior {
    /// Width of each action button.
    static let button: CGFloat = 92

    func updateTarget(_ target: inout ScrollTarget, context: TargetContext) {
        let w = Self.button
        let x = target.rect.minX
        target.rect.origin.x = [0, w, 2 * w].min { abs($0 - x) < abs($1 - x) } ?? w
    }
}
