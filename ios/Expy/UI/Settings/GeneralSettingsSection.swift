import SwiftUI

/// General preferences: swiping between tabs.
struct GeneralSettingsSection: View {
    @AppStorage("swipeBetweenTabs") private var swipeBetweenTabs = true

    var body: some View {
        SettingsSection(title: "General") {
            SettingsRow(title: "Swipe between tabs", subtitle: "Swipe left or right on a page to move to the next tab",
                        chevron: false, action: nil) {
                Toggle("Swipe between tabs", isOn: $swipeBetweenTabs).labelsHidden().tint(Theme.positive)
            }
        }
    }
}
