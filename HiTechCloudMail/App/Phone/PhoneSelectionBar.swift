import HiTechCloudMailCore
import SwiftUI

/// What the actions on the picked threads open: the Labels sheet, Snooze, and the question
/// before deleting for good. The phone's bar asks for them, and the list shows them
/// (`selectsThreads`).
@Observable
final class SelectionDesk {
    /// Whose open group the threads are picked in; nil in a list.
    private(set) var sender: String?
    var labelling: LabelRequest?
    var snoozing = false
    /// The threads to delete forever, asked first.
    var deleting: [MailThread.ID]?
    /// The snooze sheet's line: how many it snoozes.
    private(set) var snoozeCount = 0

    /// The phone's bar starts on the threads picked in an open group, or (nil) in the list.
    func take(_ sender: String?) {
        if self.sender != sender { self.sender = sender }
    }

    func snooze(_ count: Int) {
        snoozeCount = count
        snoozing = true
    }
}

/// The phone's top bar while threads are picked, in the search bar's place: ×, how many, then
/// Done (Move to inbox in Done, Spam and Trash), Trash (Delete forever in Trash), read or
/// unread, and More with Select all and the rest, by the same rules as `SelectionActionBar`
/// (`BulkOptions`). Each runs as one job on all of them; nothing picked, they wait.
struct PhoneSelectionBar: View {
    let desk: SelectionDesk
    @Environment(AppModel.self) private var app

    var body: some View {
        let options = app.bulkOptions
        let picked = app.selectedThreads.map(\.id)
        HStack(spacing: FloatingChrome.titleGap) {
            CancelSelectionButton()
            Text(picked.count, format: .number)
                .hitechcloudmailText(.headline)
                .foregroundStyle(Color.textPrimary)
                .contentTransition(.numericText())
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityLabel(picked.isEmpty ? Text("Select conversations") : Text("\(picked.count) selected"))
                .accessibilityAddTraits([.isHeader, .updatesFrequently])
            HStack(spacing: 0) {
                if let options {
                    Group {
                        if let primary = options.primary {
                            if case .restore = primary {
                                action("Move to inbox", .inbox) { act(primary) }
                            } else {
                                action("Mark done", .done) { act(primary) }
                            }
                        }
                        if options.deletesForever {
                            action("Delete forever", .trash) { desk.deleting = picked }
                        } else {
                            action("Move to trash", .trash) { act(.apply(.trash)) }
                        }
                        if options.read == .markRead {
                            action("Mark as read", .mailOpen) { act(.apply(.markRead)) }
                        } else {
                            action("Mark as unread", .mailDot) { act(.apply(.markUnread)) }
                        }
                    }
                    .disabled(picked.isEmpty)
                }
                more(options, picked: picked)
            }
            .glassEffect(.regular.interactive(), in: .capsule)
            .accessibilityElement(children: .contain)
            .accessibilityLabel(Text("Actions on selected conversations"))
        }
        .animation(.snappy(duration: 0.2), value: picked.count)
        .onChange(of: app.selection?.sender, initial: true) { _, sender in
            // It stays as the selection ends: a sheet or question of its may still be up.
            if app.selection != nil { desk.take(sender) }
        }
    }

    private func more(_ options: BulkOptions?, picked: [MailThread.ID]) -> some View {
        Menu {
            Button(app.isAllSelected ? "Deselect all" : "Select all") {
                if app.isAllSelected { app.deselectAll() } else { Task { await app.selectAll() } }
            }
            if let options, !picked.isEmpty {
                Divider()
                if options.star == .star {
                    Button("Star") { act(.apply(.star)) }
                } else {
                    Button("Remove star") { act(.apply(.unstar)) }
                }
                if options.account != nil {
                    Button("Move to…") { desk.labelling = LabelRequest(threads: picked, mode: .move) }
                }
                if options.canLabel {
                    Button("Label…") { desk.labelling = LabelRequest(threads: picked, mode: .label) }
                }
                if options.canSnooze {
                    Button("Snooze…") { desk.snooze(picked.count) }
                }
                if options.canReportSpam {
                    Button("Report spam", role: .destructive) { act(.apply(.spam)) }
                }
            }
        } label: {
            ChromeIcon(icon: .more)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text("More"))
    }

    private func act(_ action: BulkAction) {
        Task { await app.actOnSelection(action) }
    }

    /// An icon only; its name is what VoiceOver says.
    private func action(_ title: LocalizedStringKey, _ icon: HiTechCloudMailIcon, _ run: @escaping () -> Void) -> some View {
        Button(action: run) {
            BarGlyph(icon: icon)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(title))
    }

    /// The glyph, faint while nothing is picked.
    private struct BarGlyph: View {
        let icon: HiTechCloudMailIcon
        @Environment(\.isEnabled) private var isEnabled

        var body: some View {
            Icon(icon, size: FloatingChrome.glyphSize)
                .foregroundStyle(isEnabled ? Color.textPrimary : Color.textFaint)
                .frame(width: FloatingChrome.itemSize, height: FloatingChrome.itemSize)
                .contentShape(.circle)
        }
    }
}
