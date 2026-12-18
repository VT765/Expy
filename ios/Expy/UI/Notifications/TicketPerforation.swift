import SwiftUI

/// The torn line across a ticket: a dashed rule between two notches.
struct TicketPerforation: View {
    var body: some View {
        HStack(spacing: 0) {
            Circle().fill(Theme.canvas).frame(width: 18, height: 18).offset(x: -9)
            Line()
                .stroke(Theme.edge.opacity(0.16), style: StrokeStyle(lineWidth: 1.2, dash: [5, 5]))
                .frame(height: 1)
            Circle().fill(Theme.canvas).frame(width: 18, height: 18).offset(x: 9)
        }
        .accessibilityHidden(true)
    }

    private struct Line: Shape {
        func path(in rect: CGRect) -> Path {
            Path { p in
                p.move(to: CGPoint(x: 0, y: rect.midY))
                p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
            }
        }
    }
}
