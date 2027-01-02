import SwiftUI

/// The parts of the inbox's top bar (02 · Inbox), drawn by the header row over a Duo column's
/// stack (`InboxHeaderRow`) and, on the phone, by its search bar and the list's title
/// (`PhoneSearchBar`, `PhoneListTitle`): the account on the left, the
/// title with today's date in the middle (14 · Offline: what waits, in amber), search and
/// more (All or Unread, Mark all as read) on the right.
enum InboxToolbar {
    /// The account's menu: All inboxes (with more than one account) and the accounts, Add
    /// account and Settings.
    struct Account: View {
        @Environment(AppModel.self) private var app
        /// The picture's size, inside the 44 pt the finger has.
        var glyphSize = FloatingChrome.itemSize
        @Environment(\.isPhoneLayout) private var isPhoneLayout

        var body: some View {
            Menu {
                Picker(selection: shown) {
                    if app.spaceAccounts.count > 1 {
                        Text("All inboxes").tag(Shown.all)
                    }
                    ForEach(app.spaceAccounts) { account in
                        Text(verbatim: account.email).tag(Shown.account(account.id))
                    }
                } label: {
                    Text("Account")
                }
                Button("Add account") { app.addingAccount = .providers }
                // MARK: Settings
                Button("Settings") { app.showsSettings = true }
            } label: {
                AccountGlyph(size: glyphSize)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text("Accounts"))
        }

        /// What the Inbox lists: every account's, or one account's.
        private enum Shown: Hashable {
            case all
            case account(HiTechCloudMail.Account.ID)
        }

        private var shown: Binding<Shown?> {
            Binding {
                if app.isInboxMerged { return .all }
                return app.shownAccountID.map(Shown.account)
            } set: { picked in
                switch picked {
                case .all:
                    if isPhoneLayout {
                        // The phone's drawer lists every account's mailboxes with it.
                        app.showAccount(nil)
                    } else {
                        app.reconnecting = []
                        app.inboxMergesAccounts = true
                    }
                case .account(let id):
                    if isPhoneLayout {
                        app.showAccount(id)
                    } else {
                        app.inboxMergesAccounts = false
                        app.shownAccountID = id
                    }
                case nil:
                    break
                }
            }
        }
    }

    /// Mailboxes' account menu, the Inbox's avatar in the same place: Add account and
    /// Settings (the accounts themselves are listed under it).
    struct AccountActions: View {
        @Environment(AppModel.self) private var app

        var body: some View {
            Menu {
                Button("Add account") { app.addingAccount = .providers }
                // MARK: Settings
                Button("Settings") { app.showsSettings = true }
            } label: {
                AccountGlyph()
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text("Account and settings"))
        }
    }

    /// The account's picture, as large as the glass it sits on (Back's on a thread); the
    /// initials keep the size they had at 36 pt.
    struct AccountGlyph: View {
        var size = FloatingChrome.itemSize
        @Environment(AppModel.self) private var app
        /// The header avatar's initials (Figma: 13.5 pt).
        private static let initialsSize: CGFloat = 13.5

        var body: some View {
            Group {
                if let account = app.account {
                    AccountAvatar(account: account, size: size, initialsSize: Self.initialsSize)
                } else {
                    AvatarView(person: Person(name: "", email: ""), size: size, initialsSize: Self.initialsSize)
                }
            }
            .frame(width: FloatingChrome.itemSize, height: FloatingChrome.itemSize)
            .contentShape(.circle)
        }
    }

    /// "Inbox" over today's date, or over what waits while offline.
    struct Title: View {
        var wrapsAtAccessibilitySizes = false
        @Environment(AppModel.self) private var app

        var body: some View {
            // MARK: Sending: offline, the overline says so and how much waits.
            if let subtitle = app.connectionSubtitle {
                NavTitle(title: Text("Inbox"), subtitle: Text(verbatim: subtitle), subtitleColor: .accentAmber, wrapsAtAccessibilitySizes: wrapsAtAccessibilitySizes)
            } else {
                NavTitle(title: Text("Inbox"), subtitle: Text(Date.now, format: .dateTime.weekday(.wide).month(.abbreviated).day()), wrapsAtAccessibilitySizes: wrapsAtAccessibilitySizes)
            }
        }
    }

    /// Search, on its own glass.
    struct Search: View {
        @Environment(AppModel.self) private var app

        var body: some View {
            Button {
                app.isSearching = true
            } label: {
                ChromeIcon(icon: .search)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text("Search"))
        }
    }

    /// More, on the glass beside Search's.
    struct More: View {
        var body: some View {
            Menu {
                MoreItems()
            } label: {
                ChromeIcon(icon: .more)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text("More"))
        }
    }

    /// The inbox's filter and actions, shared by a column's header and the phone's title line.
    struct MoreItems: View {
        @Environment(AppModel.self) private var app

        var body: some View {
            @Bindable var app = app
            Picker(selection: $app.inboxFilter) {
                ForEach(InboxFilter.allCases) { filter in
                    Text(filter.label).tag(filter)
                }
            } label: {
                Text("Show")
            }
            .pickerStyle(.inline)
            // Not while accounts to sign in to are listed in the mail's place: it isn't in sight.
            if app.inboxAccountsToSignIn.isEmpty {
                if let key = app.inboxKey, !app.selectableThreads(in: key).isEmpty {
                    Button("Select") { withAnimation(.smooth(duration: 0.25)) { app.beginSelecting(in: key) } }
                }
                if let key = app.inboxKey { MarkAllReadButton(key: key) }
            }
        }
    }
}
