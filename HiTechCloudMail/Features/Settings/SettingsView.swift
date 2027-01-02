import SwiftUI

/// 08 · Settings: the accounts, signing in again where one is signed out, then a page for each
/// subject. It fits a phone's screen, so a swipe down anywhere closes it.
struct SettingsView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @AppStorage(Appearance.key) private var appearance = Appearance.system

    var body: some View {
        SettingsScreen(title: Text("Settings")) {
            SettingsAccounts()
            GroupCard {
                page(.notifications, Text("Notifications"), icon: .bell, divider: false, value: app.preferences.notifications ? Text("On") : Text("Off"))
                page(.appearance, Text("Appearance"), icon: .palette, value: Text(appearance.label))
                page(.lists, Text("Lists and swipes"), icon: .list)
                page(.reading, Text("Reading"), icon: .bookOpen)
                page(.composing, Text("Composing"), icon: .pen, value: undoSend)
                page(.sorting, Text("Filters and blocking"), icon: .ban, value: sortingCount > 0 ? Text(sortingCount, format: .number) : nil)
                page(.privacy, Text("Privacy & Security"), icon: .lock)
                page(.about, Text("Backup and About"), icon: .info, value: Text(verbatim: Bundle.main.version))
            }
            .padding(.top, 4)
        }
    }

    private func page(_ route: SettingsRoute, _ title: Text, icon: HiTechCloudMailIcon, divider: Bool = true, value: Text? = nil) -> some View {
        NavigationLink(value: route) {
            ListRow(title, icon: icon, divider: divider) {
                // The largest text needs the width for the row's name.
                if let value, !dynamicTypeSize.isAccessibilitySize { ListRowValue(value) }
                ListRowChevron()
            }
        }
        .buttonStyle(.plain)
    }

    /// How long a sent message can be taken back; nothing while that is off.
    private var undoSend: Text? {
        let delay = UndoSendDelay(seconds: app.preferences.undoSendSeconds)
        guard delay != .off else { return nil }
        let time = Duration.seconds(delay.seconds).formatted(.units(allowed: [.seconds], width: .narrow))
        return Text("Undo: \(time)", comment: "Settings: beside Composing, how long a sent message can be taken back (\"Undo: 10s\").")
    }

    /// The filters and the blocked addresses, across the accounts.
    private var sortingCount: Int {
        app.filterCount + app.blockedCount
    }
}
