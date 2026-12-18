import SwiftData
import SwiftUI

/// Everything the bell holds. "To log" stacks bank messages as tickets you
/// can log in one tap, open to change, or set aside; "Activity" lists the
/// app's own notifications (budget alerts, recurring entries added).
struct NotificationsView: View {
    @Environment(\.dismiss) private var dismiss
    @Query(filter: #Predicate<ExpenseCategory> { $0.deletedAt == nil }) private var categories: [ExpenseCategory]
    @State private var inbox = ReviewInbox.shared
    @State private var notices = NoticeLog.shared
    @State private var editing: Suggestion?
    /// When the list was opened: notices newer than this get the "new" dot.
    @State private var seenBefore = NoticeLog.shared.lastSeen

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 26) {
                header
                if inbox.items.isEmpty && notices.items.isEmpty {
                    NotificationsEmpty()
                }
                if !inbox.items.isEmpty { toLog }
                if !notices.items.isEmpty { activity }
            }
            .padding(.horizontal, Theme.gutter)
            .padding(.bottom, 32)
        }
        .scrollIndicators(.hidden)
        .background(Theme.canvas)
        .presentationDragIndicator(.visible)
        .presentationBackground(Theme.canvas)
        .sheet(item: $editing) { BankEntrySheet(suggestion: $0) }
        .onDisappear { notices.markSeen() }
        .animation(.snappy(duration: 0.3), value: inbox.items.map(\.id))
        .animation(.snappy(duration: 0.3), value: notices.items.map(\.id))
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            Text("Notifications").font(.app(30, .bold)).accessibilityAddTraits(.isHeader)
            Spacer()
            Button("Close", systemImage: "xmark", action: { dismiss() })
                .labelStyle(.iconOnly)
                .font(.app(15, .bold))
                .foregroundStyle(Theme.sub)
                .frame(width: 36, height: 36)
                .background(Circle().fill(Theme.raised))
                .frame(width: 44, height: 44)
                .contentShape(.circle)
        }
        .padding(.top, 20)
    }

    private var toLog: some View {
        VStack(alignment: .leading, spacing: 12) {
            NotificationSectionTitle(title: "To log", detail: "\(inbox.count) from bank messages") {
                if inbox.count > 1 {
                    Button("Log all", action: logAll).font(.app(14, .semibold)).tint(Theme.highlight)
                }
            }
            ForEach(inbox.items) { s in
                BankTicket(suggestion: s, category: categories.first { $0.id == s.categoryId },
                           log: { quickLog(s) }, edit: { editing = s }, skip: { skip(s) })
                    .transition(.asymmetric(insertion: .opacity, removal: .move(edge: .trailing).combined(with: .opacity)))
            }
        }
    }

    private var activity: some View {
        VStack(alignment: .leading, spacing: 12) {
            NotificationSectionTitle(title: "Activity", detail: nil) {
                Button("Clear", action: notices.clear).font(.app(14, .semibold)).tint(Theme.sub)
            }
            VStack(spacing: 0) {
                ForEach(notices.items) { n in
                    NoticeRow(notice: n, isNew: n.date > seenBefore, remove: { notices.remove(n) })
                    if n.id != notices.items.last?.id {
                        Divider().overlay(Theme.edge.opacity(0.08)).padding(.leading, 60)
                    }
                }
            }
            .background(RoundedRectangle(cornerRadius: 22).fill(Theme.card))
        }
    }

    /// Logs as suggested; one that needs a person first opens instead.
    private func quickLog(_ s: Suggestion) {
        if PersonRole(kind: s.kind, categoryId: s.categoryId) != nil && s.personId == nil {
            editing = s
            return
        }
        let entries = inbox.accept(s)
        Haptics.success()
        ReviewToast.added(s, entries: entries, categoryName: categories.first { $0.id == s.categoryId }?.name)
    }

    private func skip(_ s: Suggestion) {
        inbox.dismiss(s)
        Haptics.soft()
        ReviewToast.dismissed(s)
    }

    private func logAll() {
        let batch = inbox.acceptAll()
        Haptics.success()
        ReviewToast.addedAll(batch)
    }
}
