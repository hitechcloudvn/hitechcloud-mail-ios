import HiTechCloudMailCore
import SwiftUI

/// 08 · Settings · Reading: the images in mail, how a message and its conversation are shown,
/// when it counts as read, and what follows an email handled.
struct ReadingSettingsView: View {
    @Environment(AppModel.self) private var app
    @AppStorage(AfterHandling.key) private var afterHandling = AfterHandling.byDefault

    var body: some View {
        SettingsScreen(title: Text("Reading")) {
            GroupCard {
                SettingsToggleRow(title: Text("Load remote images"), icon: .image, divider: false, isOn: app.preference(\.loadImages))
                NavigationLink(value: SettingsRoute.imagesFrom) {
                    ListRow(Text("Always load images from"), icon: .users) {
                        if !app.preferences.imagesFrom.isEmpty {
                            ListRowValue(Text(app.preferences.imagesFrom.count, format: .number))
                        }
                        ListRowChevron()
                    }
                }
                .buttonStyle(.plain)
                SettingsToggleRow(title: Text("Show images in reader mode"), icon: .news, isOn: app.preference(\.readerImages))
                SettingsToggleRow(title: Text("Show original formatting"), icon: .brush, isOn: app.preference(\.originalView))
            }
            GroupFootnote("Original formatting shows mail as its sender designed it. Images can tell senders you opened their mail; tracking pixels are never loaded. Senders you trust can always load theirs. Turn off images in reader mode for plain reading: an email with images can still show them.")

            GroupCard {
                SettingsToggleRow(title: Text("Darken emails in dark theme"), icon: .moon, divider: false, isOn: app.preference(\.darkEmails))
                SettingsMenuRow(
                    title: Text("Show attachments"), icon: .clip,
                    options: AttachmentsPlace.allCases, selection: app.preference(\.attachmentsPlace)
                ) { Text($0.label) }
                SettingsToggleRow(title: Text("Newest message first"), icon: .sort, isOn: app.preference(\.newestFirst))
                SettingsMenuRow(
                    title: Text("Mark as read"), icon: .eye,
                    options: MarkReadChoice.allCases, selection: app.preference(\.markRead)
                ) { Text($0.label) }
            }

            // Beside a list (iPad), the next one always takes its place.
            if UIDevice.current.userInterfaceIdiom == .phone {
                GroupCard {
                    SettingsMenuRow(
                        title: Text("After handling an email"), icon: .done, divider: false,
                        options: AfterHandling.allCases, selection: $afterHandling
                    ) { Text($0.label) }
                }
                .padding(.top, 8)
                GroupFootnote("After Done, Snooze, Move to trash or Report spam.")
            }
        }
    }
}
