import CoreGraphics

/// Snap heights for the insights drawer, from the space it has.
/// Tune the drawer here.
struct DrawerMetrics: Equatable {
    /// Height of the area the drawer can rise into (the page above Save).
    let container: CGFloat
    /// Empty space under the form: the collapsed peek fills it.
    let freeSpace: CGFloat
    /// Height of the half-open carousel (cards + page dots), measured.
    let firstRow: CGFloat

    /// Grabber + title row.
    static let header: CGFloat = 64
    /// The peek needs room for the grabber and one line of numbers.
    static let minPeek: CGFloat = 64
    /// Never taller than this, however much space is free.
    static let maxPeek: CGFloat = 180
    /// Gap kept between the form and the peek.
    static let peekGap: CGFloat = 10
    /// Page left showing above the fully open drawer, so there's always
    /// somewhere to tap to close it (like a sheet).
    static let topInset: CGFloat = 56

    /// Zero when there's no room: the drawer can still open from "Today: ₹X".
    var peek: CGFloat { max(0, min(Self.maxPeek, freeSpace - Self.peekGap)) }
    /// No peek when the keyboard (or the number pad) leaves no room for it.
    var isAvailable: Bool { peek >= Self.minPeek }
    var full: CGFloat { max(peek, container - Self.topInset) }
    /// Just enough for the carousel, but always clearly above the peek.
    var half: CGFloat { min(full, max(Self.header + firstRow + 20, peek + 120)) }

    func height(_ d: DrawerDetent) -> CGFloat {
        switch d {
        case .peek: peek
        case .half: half
        case .full: full
        }
    }

    /// Where a swipe should land: the detent nearest to where the drawer
    /// would coast to at its release velocity.
    func target(projected: CGFloat) -> DrawerDetent {
        DrawerDetent.allCases.min { abs(height($0) - projected) < abs(height($1) - projected) } ?? .peek
    }

    /// 0 at the peek, 1 at half.
    func opening(_ h: CGFloat) -> Double { Self.unit(h, peek, half) }
    /// 0 at half, 1 fully open.
    func expanding(_ h: CGFloat) -> Double { Self.unit(h, half, full) }

    private static func unit(_ h: CGFloat, _ a: CGFloat, _ b: CGFloat) -> Double {
        b > a ? Double(min(1, max(0, (h - a) / (b - a)))) : (h >= b ? 1 : 0)
    }
}
