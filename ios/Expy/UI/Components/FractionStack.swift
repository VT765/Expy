import SwiftUI

/// Lays its subviews side by side across the full width, each as wide as
/// its share (shares are normalised), with a hairline gap between them.
struct FractionStack: Layout {
    let shares: [Double]
    var gap = 2.0

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        CGSize(width: proposal.width ?? 100, height: proposal.height ?? 12)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let total = shares.prefix(subviews.count).reduce(0, +)
        guard total > 0 else { return }
        let usable = max(0, bounds.width - gap * Double(max(0, subviews.count - 1)))
        var x = bounds.minX
        for (i, s) in subviews.enumerated() {
            let w = usable * (i < shares.count ? shares[i] : 0) / total
            s.place(at: CGPoint(x: x, y: bounds.minY), proposal: ProposedViewSize(width: w, height: bounds.height))
            x += w + gap
        }
    }
}
