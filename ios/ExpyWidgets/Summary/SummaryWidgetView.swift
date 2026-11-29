import SwiftUI
import WidgetKit

/// Picks the layout for the widget's size.
struct SummaryWidgetView: View {
    let snapshot: WidgetSnapshot
    @Environment(\.widgetFamily) private var family

    var body: some View {
        if family == .systemSmall {
            SummarySmallView(snapshot: snapshot)
        } else {
            SummaryMediumView(snapshot: snapshot)
        }
    }
}
