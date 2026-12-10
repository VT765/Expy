import SwiftUI

/// Me | Others as the iOS segmented control. Others is set automatically
/// when the note names a relation; picking Me undoes it.
struct MeOthersToggle: View {
    let forOthers: Bool
    let set: (Bool) -> Void
    /// Stretch across the row instead of hugging the labels.
    var expands = false
    @State private var choice = false

    var body: some View {
        Picker("Spent for", selection: $choice) {
            Text("Me").tag(false)
            Text("Others").tag(true)
        }
        .pickerStyle(.segmented)
        .fixedSize(horizontal: !expands, vertical: false)
        .onAppear { choice = forOthers }
        // Follow the note's auto-switch, and report taps back to the model.
        .onChange(of: forOthers) { _, value in choice = value }
        .onChange(of: choice) { _, value in if value != forOthers { set(value) } }
    }
}
