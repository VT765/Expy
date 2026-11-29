import SwiftUI

/// A Settings section on its own pushed page (Recurring, Categories…), with
/// the same canvas and gutters as the main Settings page.
struct SettingsPage<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content

    var body: some View {
        ScrollView {
            content
                .padding(.horizontal, Theme.gutter)
                .padding(.bottom, 32)
        }
        .background(Theme.canvas)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
