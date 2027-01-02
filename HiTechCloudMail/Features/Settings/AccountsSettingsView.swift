import HiTechCloudMailCore
import SwiftUI

/// Settings › Accounts and Spaces: every account under its Space, in order, with the system's
/// handles always there. A Space dragged takes its accounts along; an account dragged under
/// another Space moves to it. A tap opens the account's page or the Space's. Without Spaces, the
/// accounts alone, and what makes the first Space.
struct AccountsSettingsView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.openSettingsPage) private var open
    @State private var editing: SpaceSheetMode?
    @State private var deleting: HiTechCloudMailCore.Space?
    @State private var list = AccountRows()

    /// The page's name, and its row's in Settings.
    static func title(accounts: Int, hasSpaces: Bool) -> Text {
        accounts > 1 || hasSpaces
            ? Text("Accounts and Spaces", comment: "Settings: the row and page of the accounts, in their Spaces (groups of accounts) and their order.")
            : Text("Account")
    }

    private var title: Text { Self.title(accounts: app.allAccounts.count, hasSpaces: app.hasSpaces) }

    var body: some View {
        AccountSignIn { signingIn, signIn in
            List {
                // Around the rows, not among them: a drag let go over a line that can't move is
                // refused, and over these it goes to the nearest end.
                Section {
                    ForEach(list.rows) { row in
                        self.row(row, signingIn: signingIn, signIn: signIn)
                    }
                    .onMove(perform: move)
                } header: {
                    header
                } footer: {
                    if app.allAccounts.count > 1 || app.hasSpaces { hint }
                }
                .listRowInsets(EdgeInsets())
                .listRowSeparator(.hidden)
                if !app.hasSpaces, app.allAccounts.count > 1 {
                    Section { split }
                        .listRowInsets(EdgeInsets())
                        .listRowSeparator(.hidden)
                        .listSectionSeparator(.hidden)
                }
            }
            // Inset, the system would round the list's ends its own way, over the cards'.
            .listStyle(.grouped)
            .scrollContentBackground(.hidden)
            .contentMargins(.horizontal, 20, for: .scrollContent)
            .contentMargins(.top, 4, for: .scrollContent)
            .environment(\.defaultMinListRowHeight, 0)
            .environment(\.editMode, .constant(.active))
            .environment(\.sectionHeaderColor, .textSecondary)
        }
        .background(Color.surfaceRaised)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                title
                    .hitechcloudmailText(.headline)
                    .foregroundStyle(Color.textPrimary)
                    .lineLimit(1)
                    .accessibilityAddTraits(.isHeader)
            }
        }
        .onChange(of: app.arrangement, initial: true) { _, fresh in list.rows = fresh.rows }
        .spaceEditing($editing, deleting: $deleting)
    }

    // MARK: Around the list

    private var header: some View {
        HStack(alignment: .lastTextBaseline) {
            SectionHeader("ACCOUNTS")
            Menu {
                Button(action: app.addAccountFromSettings) {
                    Label { Text("Account") } icon: { Icon(.mail) }
                }
                Button { editing = .new(shows: false) } label: {
                    Label { Text("Space", comment: "Settings › an account: the Space it is in.") } icon: { Icon(.layers) }
                }
            } label: {
                HStack(spacing: 5) {
                    Icon(.plus, size: 16)
                    Text("Add").hitechcloudmailText(.subheadMedium)
                }
                .foregroundStyle(Color.accent)
                // 44 pt to the finger, without a taller title.
                .padding(.vertical, 12)
                .padding(.leading, 12)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .padding(.vertical, -12)
            .padding(.trailing, 4)
        }
        .padding(.bottom, app.hasSpaces ? 0 : 8)
        .textCase(nil)
    }

    /// What the handles are for.
    private var hint: some View {
        GroupFootnote(
            app.hasSpaces
                ? Text("Drag a Space to change its place in the switcher, or drag an account into another Space to move it there.", comment: "Settings › Spaces while reordering.")
                : Text("Drag an account to change its place here, in All inboxes and in Compose.")
        )
        .padding(.top, 6)
    }

    /// Makes the first Space.
    private var split: some View {
        Button { editing = .new(shows: false) } label: { splitLabel }
            .buttonStyle(.plain)
            .listRowBackground(ListCardBackground(isFirst: true, isLast: true))
    }

    private var splitLabel: some View {
        HStack(spacing: 12) {
            Icon(.layers)
                .foregroundStyle(Color.accent)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 0) {
                Text("Split into Spaces", comment: "Settings › Accounts and Spaces, without Spaces: makes the first one.")
                    .hitechcloudmailText(.body)
                    .foregroundStyle(Color.textPrimary)
                Text("One inbox for each group of accounts", comment: "Settings › Accounts and Spaces: under Split into Spaces.")
                    .hitechcloudmailText(.footnote)
                    .foregroundStyle(Color.textTertiary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            ListRowChevron()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }

    // MARK: Rows

    @ViewBuilder
    private func row(
        _ row: AccountArrangement.Row, signingIn: Account.ID?, signIn: @escaping (Account) -> Void
    ) -> some View {
        switch row {
        case .space(let id):
            if let space = app.spaces.first(where: { $0.id == id }) {
                spaceRow(space)
                    .moveDisabled(app.spaces.count < 2)
                    .listRowBackground(Color.clear)
            }
        case .account(let id):
            if let account = app.account(id) {
                let asks = app.needsSignIn(account)
                SettingsAccountRow(
                    account: account, isSigningIn: signingIn == id,
                    signIn: asks ? { signIn(account) } : nil
                )
                .moveDisabled(list.rows.count < 2)
                .listRowBackground(AccountRowBackground(row: row, list: list, isAmber: asks))
            }
        case .empty:
            Text("No accounts. Drag one here.", comment: "Settings › Accounts and Spaces: in a Space with no account.")
                .hitechcloudmailText(.subhead)
                .foregroundStyle(Color.textTertiary)
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .moveDisabled(true)
                .listRowBackground(ListCardBackground(isFirst: true, isLast: true))
        }
    }

    private func spaceRow(_ space: HiTechCloudMailCore.Space) -> some View {
        Button { open?(.space(space.id)) } label: {
            HStack(spacing: 8) {
                SpaceGlyph(space, size: 20)
                    .foregroundStyle(SpaceTint(space.color).ink)
                Text(verbatim: space.name)
                    .hitechcloudmailText(.subheadMedium)
                    .foregroundStyle(Color.textPrimary)
                    .lineLimit(1)
                ListRowChevron()
                Spacer(minLength: 8)
                if let quiet = Self.quiet(space) {
                    HStack(spacing: 4) {
                        Icon(.bellOff, size: 14)
                        quiet.hitechcloudmailText(.footnote).lineLimit(1)
                    }
                    .foregroundStyle(Color.textTertiary)
                }
            }
            .padding(.horizontal, 4)
            .padding(.top, 14)
            .padding(.bottom, 10)
            .contentShape(.rect)
            .accessibilityElement(children: .combine)
        }
        .buttonStyle(.plain)
    }

    /// What a Space keeps quiet: everything (muted), or only the badge.
    private static func quiet(_ space: HiTechCloudMailCore.Space) -> Text? {
        if space.muted { return Text("Muted", comment: "Settings › Spaces: after a muted Space's accounts.") }
        if space.hiddenFromBadge { return Text("Not on badge", comment: "Settings › Spaces: after the accounts of a Space kept off the badge.") }
        return nil
    }

    private func move(_ source: IndexSet, _ destination: Int) {
        let arrangement = app.arrangement
        // A drag while the last one is being kept would count from other rows.
        guard source.count == 1, let from = source.first, list.rows == arrangement.rows,
              let change = arrangement.change(from: from, to: destination) else { return }
        list.rows = arrangement.applying(change)
        Task {
            await app.arrange(change)
            // Refused, the engine's rows did not change: they are put back.
            list.rows = app.arrangement.rows
        }
    }
}
