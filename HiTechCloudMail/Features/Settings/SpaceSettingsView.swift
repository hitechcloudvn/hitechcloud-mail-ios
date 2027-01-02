import HiTechCloudMailCore
import SwiftUI

/// Settings › Accounts and Spaces › a Space: how it looks in the bar, its name, its accounts,
/// each to move to another Space, the others' to move here, whether it notifies and counts on
/// the badge, its icon and colour, and deleting it. What changes is kept at once.
struct SpaceSettingsView: View {
    let spaceID: String
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var name = ""
    @State private var icon: String?
    @State private var color: String?
    @State private var editing: SpaceSheetMode?
    @State private var deleting: HiTechCloudMailCore.Space?
    @FocusState private var isNaming: Bool

    private var space: HiTechCloudMailCore.Space? { app.spaces.first { $0.id == spaceID } }

    var body: some View {
        SettingsScreen(title: Text("Space", comment: "Settings › an account: the Space it is in.")) {
            if let space {
                SpacePreview(name: trimmed, icon: icon, color: color)
                nameGroup
                accountsGroup(space)
                notificationsGroup(space)
                SectionHeader("ICON")
                GroupCard { SpaceIconPicker(name: name, color: color, icon: $icon) }
                SectionHeader("COLOR")
                GroupCard { SpaceColorPicker(color: $color) }
                deleteGroup(space)
            }
        }
        .scrollDismissesKeyboard(.immediately)
        .onAppear(perform: read)
        .onChange(of: name) { _, typed in
            // One line, at most as long as the engine keeps, never half an emoji.
            let line = SpaceName.fitting(typed)
            if line != typed { name = line }
        }
        .onChange(of: isNaming) { _, focused in
            if !focused { keep() }
        }
        .onChange(of: icon) { keep() }
        .onChange(of: color) { keep() }
        .onDisappear(perform: keep)
        // Deleted: back to the list.
        .onChange(of: space == nil) { _, gone in
            if gone { dismiss() }
        }
        .spaceEditing($editing, deleting: $deleting)
    }

    // MARK: Groups

    private var nameGroup: some View {
        GroupCard {
            FieldRow("Name", divider: false) {
                TextField(text: $name, prompt: Text.fieldPrompt("Name")) { Text("Name") }
                    .textInputAutocapitalization(.words)
                    .submitLabel(.done)
                    .focused($isNaming)
            }
        }
    }

    @ViewBuilder
    private func accountsGroup(_ space: HiTechCloudMailCore.Space) -> some View {
        let members = app.accounts(in: space)
        let others = app.allAccounts.filter { $0.space != space.id }
        SectionHeader("ACCOUNTS")
        GroupCard {
            ForEach(Array(members.enumerated()), id: \.element.id) { index, account in
                memberRow(account, divider: index > 0)
            }
            if members.isEmpty {
                ListRow(Text("No accounts", comment: "Settings › Spaces: a Space with no account."), titleColor: .textTertiary, divider: false)
            }
            if !others.isEmpty { bringRow(others) }
        }
    }

    private func memberRow(_ account: Account, divider: Bool) -> some View {
        // The largest sizes put Move to under the address.
        let isLarge = dynamicTypeSize.isAccessibilitySize
        let layout = isLarge
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 12))
        return layout {
            HStack(spacing: 12) {
                AccountAvatar(account: account, size: 28)
                VStack(alignment: .leading, spacing: 0) {
                    Text(verbatim: account.name)
                        .hitechcloudmailText(.body)
                        .foregroundStyle(Color.textPrimary)
                    Text(verbatim: account.email)
                        .hitechcloudmailText(.footnote)
                        .foregroundStyle(Color.textTertiary)
                }
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .accessibilityElement(children: .combine)
            moveMenu(account)
                .padding(.leading, isLarge ? 40 : 0)
        }
        .padding(.leading, 16)
        .padding(.trailing, 12)
        .padding(.vertical, 6)
        .overlay(alignment: .top) {
            if divider { Divider().overlay(Color.borderSubtle) }
        }
    }

    /// To another Space, or a new one.
    private func moveMenu(_ account: Account) -> some View {
        Menu {
            ForEach(app.spaces.filter { $0.id != spaceID }, id: \.id) { space in
                Button {
                    Task { await app.placeAccount(account.id, in: space.id) }
                } label: {
                    Label { Text(verbatim: space.name) } icon: { SpaceGlyph(space) }
                }
            }
            Divider()
            Button { editing = .new(shows: false, moving: [account.id]) } label: {
                Label { Text("New Space", comment: "Spaces: the switcher's + button, and the title of its sheet.") } icon: { Icon(.plus) }
            }
        } label: {
            Text("Move to")
                .hitechcloudmailText(.subheadMedium)
                .foregroundStyle(Color.accent)
                .lineLimit(1)
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(Color.surfaceSelected, in: .capsule)
                .frame(minHeight: 44)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .fixedSize()
        .accessibilityHint(Text(verbatim: account.email))
    }

    private func bringRow(_ others: [Account]) -> some View {
        Menu {
            ForEach(others) { account in
                Button {
                    Task { await app.placeAccount(account.id, in: spaceID) }
                } label: {
                    Text(verbatim: account.name)
                    Text(verbatim: account.email)
                }
            }
        } label: {
            ListRow(
                Text("Move an account here", comment: "Settings › a Space: a menu of the other Spaces' accounts, to move one into this Space."),
                icon: .plus, titleColor: .accent, iconSlot: 28
            )
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func notificationsGroup(_ space: HiTechCloudMailCore.Space) -> some View {
        SectionHeader("NOTIFICATIONS")
        GroupCard {
            SettingsToggleRow(
                title: Text("Mute notifications", comment: "Spaces: a Space's menu: its accounts' new mail stops notifying."),
                icon: .bellOff, divider: false,
                isOn: Binding { space.muted } set: { muted in Task { await app.muteSpace(space.id, muted: muted) } }
            )
            SettingsToggleRow(
                title: Text("Show on badge", comment: "Spaces: a Space's menu: the app icon's badge counts its unread mail again."),
                icon: .mailDot,
                isOn: Binding { !space.muted && !space.hiddenFromBadge } set: { shown in
                    Task { await app.hideSpaceFromBadge(space.id, hidden: !shown) }
                }
            )
            // Muted, it is off the badge whatever this says.
            .disabled(space.muted)
            .opacity(space.muted ? 0.5 : 1)
        }
        GroupFootnote(Text("A muted Space sends no notifications and shows no badge, only a grey dot.", comment: "Settings › Spaces: under Quiet when muted."))
    }

    private func deleteGroup(_ space: HiTechCloudMailCore.Space) -> some View {
        GroupCard {
            Button { deleting = space } label: {
                ListRow(
                    Text("Delete Space…", comment: "Spaces: a Space's menu, asks first."),
                    icon: .trash, titleColor: .accentRose, iconColor: .accentRose, divider: false
                )
            }
            .buttonStyle(.plain)
        }
        .padding(.top, 12)
    }

    // MARK: State

    private var trimmed: String { name.trimmingCharacters(in: .whitespaces) }

    private func read() {
        guard let space else { return }
        name = space.name
        icon = SpaceIcon(space.icon)?.rawValue
        color = space.color?.lowercased()
    }

    /// Keeps what the page shows, when it changed. A name left empty goes back to the last one.
    private func keep() {
        guard let space else { return }
        if trimmed.isEmpty { name = space.name }
        let name = trimmed, icon = icon, color = color
        guard name != space.name || icon != SpaceIcon(space.icon)?.rawValue || color != space.color?.lowercased() else { return }
        Task { await app.updateSpace(spaceID, name: name, icon: icon, color: color) }
    }
}
