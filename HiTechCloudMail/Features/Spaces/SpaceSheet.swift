import HiTechCloudMailCore
import SwiftUI

/// 18 · Spaces · New Space (and Edit Space): its name, the accounts of other
/// Spaces to move into it, each with the Space it is in now, its icon (the Letter or one of the
/// kit's glyphs) and its colour (none, the accent, or the palette's). Over them, the Space as
/// it will look in the bar. Settings edits a Space on its own page (`SpaceSettingsView`).
struct SpaceSheet: View {
    let mode: SpaceSheetMode
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var icon: String?
    @State private var color: String?
    /// The accounts checked to move here.
    @State private var moving: Set<Account.ID> = []
    @FocusState private var isNaming: Bool

    var body: some View {
        VStack(spacing: 0) {
            header
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    if isFirst {
                        Text("Keep work and life apart: a Space groups your accounts, and Mailboxes shows one at a time.", comment: "Settings › Spaces before there are any: what they are.")
                            .hitechcloudmailText(.subhead)
                            .foregroundStyle(Color.textSecondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 4)
                    }
                    SpacePreview(name: trimmed, icon: icon, color: color)
                    GroupCard {
                        FieldRow("Name", divider: false) {
                            TextField(text: $name, prompt: Text.fieldPrompt("Name")) { Text("Name") }
                                .textInputAutocapitalization(.words)
                                .submitLabel(.done)
                                .focused($isNaming)
                                .onSubmit(save)
                        }
                    }
                    if !others.isEmpty {
                        SectionHeader("ACCOUNTS")
                        GroupCard {
                            ForEach(Array(others.enumerated()), id: \.element.id) { index, account in
                                accountRow(account, divider: index > 0)
                            }
                        }
                        if let whereTheyGo { GroupFootnote(whereTheyGo) }
                    }
                    SectionHeader("ICON")
                    GroupCard { SpaceIconPicker(name: name, color: color, icon: $icon) }
                    SectionHeader("COLOR")
                    GroupCard { SpaceColorPicker(color: $color) }
                }
                .padding(.horizontal, 20)
                .padding(.top, 4)
                .padding(.bottom, 40)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .presentationBackground(Color.surfaceRaised)
        .onAppear(perform: start)
        .onChange(of: name) { _, typed in
            // One line, at most as long as the engine keeps, never half an emoji.
            let line = SpaceName.fitting(typed)
            if line != typed { name = line }
        }
    }

    // MARK: Parts

    private var header: some View {
        HStack(spacing: 8) {
            GlassIconButton(icon: .x, label: "Cancel") { dismiss() }
            title
                .hitechcloudmailText(.headline)
                .foregroundStyle(Color.textPrimary)
                .lineLimit(1)
                .frame(maxWidth: .infinity)
                .accessibilityAddTraits(.isHeader)
            GlassIconButton(icon: .check, label: isNew ? "Create" : "Save", action: save)
                .disabled(trimmed.isEmpty)
                .opacity(trimmed.isEmpty ? 0.4 : 1)
        }
        .padding(.horizontal, 16)
        .padding(.top, 18)
        .padding(.bottom, 12)
    }

    private var title: Text {
        isNew
            ? Text("New Space", comment: "Spaces: the switcher's + button, and the title of its sheet.")
            : Text("Edit Space", comment: "Spaces: the title of the sheet that edits a Space.")
    }

    /// What becomes of the accounts: those checked, or for the first Space the others.
    private var whereTheyGo: Text? {
        guard isFirst else {
            return Text("Checked accounts move here from their Space.", comment: "Spaces: under the accounts in New Space and Edit Space.")
        }
        guard moving.count < others.count else { return nil }
        return Text("The other accounts go in “\(AppModel.firstSpaceName)”.", comment: "Spaces: under the accounts in New Space, for the first one. The name is the other Space's (\"Personal\"), made with it.")
    }

    private func accountRow(_ account: Account, divider: Bool) -> some View {
        let isChecked = moving.contains(account.id)
        return Button {
            if isChecked { moving.remove(account.id) } else { moving.insert(account.id) }
        } label: {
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
                if let space = app.space(of: account.id) {
                    Text(verbatim: space.name)
                        .hitechcloudmailText(.subhead)
                        .foregroundStyle(Color.textTertiary)
                        .lineLimit(1)
                }
                Icon(.check)
                    .foregroundStyle(Color.accent)
                    .opacity(isChecked ? 1 : 0)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .contentShape(.rect)
            .overlay(alignment: .top) {
                if divider { Divider().overlay(Color.borderSubtle) }
            }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isChecked ? .isSelected : [])
    }

    // MARK: State

    private var isNew: Bool {
        if case .new = mode { true } else { false }
    }

    /// The first Space is being made.
    private var isFirst: Bool { isNew && !app.hasSpaces }

    private var editing: HiTechCloudMailCore.Space? {
        if case .edit(let space) = mode { space } else { nil }
    }

    private var trimmed: String {
        name.trimmingCharacters(in: .whitespaces)
    }

    /// The accounts not in this Space (every account for a new one), to move here.
    private var others: [Account] {
        guard let editing else { return app.allAccounts }
        return app.allAccounts.filter { $0.space != editing.id }
    }

    private func start() {
        if let editing {
            name = editing.name
            icon = SpaceIcon(editing.icon)?.rawValue
            color = editing.color?.lowercased()
        } else {
            name = ""
            icon = nil
            color = app.newSpaceColor
            if case .new(_, let checked) = mode { moving = Set(checked) }
        }
        isNaming = true
    }

    private func save() {
        let name = trimmed
        guard !name.isEmpty else { return }
        let icon = icon
        let color = color
        let mode = mode
        // In the accounts' order, as the engine lists them.
        let checked = moving
        let ordered = app.allAccounts.map(\.id).filter { checked.contains($0) }
        dismiss()
        Task {
            switch mode {
            case .new(let shows, _):
                await app.addSpace(name: name, icon: icon, color: color, moving: ordered, shows: shows)
            case .edit(let space):
                await app.updateSpace(space.id, name: name, icon: icon, color: color)
                for account in ordered { await app.setAccountSpace(account, to: space.id) }
            }
        }
    }
}
