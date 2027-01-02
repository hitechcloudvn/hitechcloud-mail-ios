import SwiftUI

/// 08 · Settings · Filters and blocking: what keeps mail out of the inbox.
struct SortingSettingsView: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        SettingsScreen(title: Text("Filters and blocking")) {
            GroupCard {
                NavigationLink(value: SettingsRoute.filters) {
                    ListRow(Text("Filters"), icon: .sort, divider: false) {
                        if app.filterCount > 0 { ListRowValue(Text(app.filterCount, format: .number)) }
                        ListRowChevron()
                    }
                }
                .buttonStyle(.plain)
                NavigationLink(value: SettingsRoute.blockedSenders) {
                    ListRow(Text("Blocked senders"), icon: .ban) {
                        if app.blockedCount > 0 { ListRowValue(Text(app.blockedCount, format: .number)) }
                        ListRowChevron()
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }
}
