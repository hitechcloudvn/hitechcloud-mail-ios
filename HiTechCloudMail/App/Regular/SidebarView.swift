import HiTechCloudMailCore
import SwiftUI

/// The kit's iPad/Sidebar: Mailboxes with the button that hides it, Search, the accounts
/// (All inboxes first), the account's Split Inbox and mailboxes (or, with All inboxes, every
/// account's), its labels, and Settings at the foot. Picking one shows it in the list.
///
/// The phone's drawer is the same list (`PhoneDrawer`), with what the phone has nowhere else:
/// Appearance beside the title, the accounts' order, labels that fold, and New label.
struct SidebarView: View {
    @Binding var list: ListChoice
    /// In the phone's drawer: the finger's way back over the list, which closes it.
    var closing: DrawerPan?
    /// Hides the sidebar.
    let hide: () -> Void
    @Environment(AppModel.self) private var app
    @State private var labelEdit: LabelEdit?
    /// The labels folded in the drawer, the labels inside them hidden.
    @AppStorage(LabelFolds.key) private var folds = ""
    /// Debug builds open it at launch, for screenshots: `-EditAccounts YES`.
    @State private var isEditingAccounts = DemoLaunch.bool("EditAccounts")

    private var isDrawer: Bool { closing != nil }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            header
            // The phone's is over its lists.
            if !isDrawer { SidebarSearchField { app.isSearching = true } }
            // The list runs down to Settings' line, and scrolls its last row clear of it.
            VStack(spacing: 0) {
                Group {
                    if isDrawer, isEditingAccounts {
                        AccountOrderList()
                    } else if let closing {
                        mailboxes.gesture(closing)
                    } else {
                        // MARK: Spaces: a sideways swipe steps, as on a Duo's Mailboxes.
                        mailboxes.stepsSpaces()
                    }
                }
                // MARK: Spaces: the switcher, as at the bottom of the Mac's sidebar.
                SpaceSwitcher()
                    .padding(.top, 8)
                footer
            }
        }
        .padding(12)
        .frame(maxHeight: .infinity, alignment: .top)
        .toolbar(.hidden, for: .navigationBar)
        .task { await app.loadTemplates() }
        .task(id: app.accountID) {
            guard let id = app.accountID else { return }
            await app.showMailboxes(id)
        }
        .task(id: app.showsEveryAccount) {
            guard app.showsEveryAccount else { return }
            for account in app.spaceAccounts where account.id != app.accountID {
                await app.showMailboxes(account.id)
            }
        }
        .labelEditing($labelEdit)
        // Another Space shown: its All inboxes, or its account's inbox, where it opened.
        // The phone's root does as much (`PhoneRootView`), and the drawer stays.
        .onChange(of: app.activeSpace) {
            guard !isDrawer else { return }
            list = app.showsEveryAccount ? .listing(.allInboxes) : .inbox
        }
    }

    private var mailboxes: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 2) {
                // MARK: Spaces: a Space with no account offers to add or move one.
                if app.isInEmptySpace, let space = app.shownSpace {
                    EmptySpaceView(space: space)
                        .padding(.top, 8)
                    templates
                } else {
                    accounts
                    templates
                    if app.showsEveryAccount {
                        everyAccount
                    } else if let account = app.account {
                        // What is selected takes the account's colour, as on the Mac.
                        sections(of: account)
                            .environment(\.accountTint, account.tint)
                    }
                }
            }
        }
        .contentMargins(.bottom, 8, for: .scrollContent)
        .scrollIndicators(.hidden)
        .scrollEdgeEffectStyle(.soft, for: .all)
    }

    private var header: some View {
        HStack {
            Text("Mailboxes")
                .hitechcloudmailText(.title)
                .foregroundStyle(Color.textPrimary)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            if !isDrawer {
                GlassIconButton(icon: .sidebar, label: "Hide sidebar", action: hide)
            } else if isEditingAccounts {
                Button {
                    withAnimation(.smooth) { isEditingAccounts = false }
                } label: {
                    Text("Done")
                        .hitechcloudmailText(.bodyMedium)
                        .frame(height: FloatingChrome.itemSize - 8)
                }
                .buttonStyle(.glassProminent)
                .tint(Color.accent)
            } else {
                AppearanceButton()
                    .chromeGlass()
            }
        }
        .padding(.leading, 8)
    }

    private var footer: some View {
        SidebarRow(icon: .settings, title: Text("Settings")) {
            if isDrawer { hide() }
            app.showsSettings = true
        }
            .padding(.top, 8)
            .overlay(alignment: .top) { Rectangle().fill(Color.borderSubtle).frame(height: 1) }
    }

    // MARK: Accounts

    @ViewBuilder
    private var accounts: some View {
        HStack(alignment: .lastTextBaseline) {
            if let space = app.shownSpace {
                header("ACCOUNTS · \(space.name.uppercased())")
            } else {
                header("ACCOUNTS")
            }
            if isDrawer, app.allAccounts.count > 1 {
                Button {
                    withAnimation(.smooth) { isEditingAccounts = true }
                } label: {
                    Text("Edit")
                        .hitechcloudmailText(.subheadMedium)
                        .foregroundStyle(Color.accent)
                        .padding(.horizontal, 8)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityHint(Text("Puts the accounts in order"))
            }
        }
        if app.spaceAccounts.count > 1 {
            SidebarRow(
                icon: .mail, title: Text("All inboxes"), count: app.allInboxesUnread,
                isSelected: list == .listing(.allInboxes)
            ) {
                app.showsEveryAccount = true
                list = .listing(.allInboxes)
            }
        }
        ForEach(app.spaceAccounts) { account in
            // The account shown is picked too, unless every account's are (All inboxes). Its
            // nickname or full address, cut short with "…" when the sidebar is too narrow
            // for it, and its colour for the selection, as the Mac's sidebar.
            SidebarRow(
                title: Text(verbatim: account.nickname.isEmpty ? account.email : account.nickname), count: app.inboxUnread(account.id),
                isSelected: !app.showsEveryAccount && account.id == app.accountID
            ) {
                // The phone's Inbox goes with it.
                if isDrawer { app.showAccount(account.id) } else { app.showsEveryAccount = false }
                list = .inbox
                Task {
                    await app.selectAccount(account.id)
                    await app.selectSplit(nil)
                }
            } leading: {
                AccountAvatar(account: account, size: 24, initialsSize: 9)
            }
            .environment(\.accountTint, account.tint)
        }
    }

    // MARK: Templates

    /// The mail templates, apart from the accounts: all of them use the same.
    private var templates: some View {
        SidebarRow(icon: .fileText, title: Text("Templates"), count: app.templates.count, isSelected: list == .templates) {
            list = .templates
        }
        .padding(.top, 8)
    }

    // MARK: Every account

    @ViewBuilder
    private var everyAccount: some View {
        if let space = app.shownSpace {
            header("MAILBOX · \(space.name.uppercased())")
        } else {
            header("MAILBOX · EVERY ACCOUNT")
        }
        ForEach(app.everyAccountMailboxes, id: \.self) { mailbox in
            row(mailbox, key: .every(mailbox), count: app.everyCount(mailbox))
            if mailbox == .snoozed { scheduled(.every) }
        }
    }

    // MARK: The account shown

    @ViewBuilder
    private func sections(of account: Account) -> some View {
        let name = account.name.uppercased()
        if app.hasSplitInbox(account.id) {
            header("INBOX CATEGORIES · \(name)")
            inbox(nil, icon: .inbox, title: Text("Inbox"))
            ForEach(app.splits(account.id)) { category in
                inbox(category, icon: category.icon, title: Text(category.title))
            }
            header("MAILBOX · \(name)")
        } else {
            header("MAILBOX · \(name)")
            inbox(nil, icon: .inbox, title: Text("Inbox"))
        }
        ForEach(app.mailboxes(account.id, in: .mailboxes), id: \.mailbox) { entry in
            row(entry.mailbox, key: ListingKey(account: account.id, mailbox: entry.mailbox), count: app.count(entry.mailbox, in: account.id))
            if entry.mailbox == .snoozed { scheduled(ScheduledList(account: account.id)) }
        }
        let labels = app.labels(account.id)
        let names = Set(labels.map(\.name))
        let shown = LabelTree.nodes(labels).filter { !isDrawer || !LabelFolds.isHidden($0, in: account.id, among: names, folds) }
        if !labels.isEmpty || isDrawer {
            // An IMAP or Microsoft account has folders, as the Mac calls them; Gmail and JMAP labels.
            header(account.kind.hasLabels ? "LABELS · \(name)" : "FOLDERS · \(name)")
            ForEach(shown) { node in
                let label = node.label
                let key = ListingKey(account: account.id, mailbox: .label(id: label.id))
                SidebarRow(
                    title: Text(verbatim: node.own), count: app.count(.label(id: label.id), in: account.id),
                    isSelected: list == .listing(key), fold: fold(node, in: account.id)
                ) {
                    list = .listing(key)
                } leading: {
                    Icon(.tag).foregroundStyle(node.tint)
                        .padding(.leading, 22 * CGFloat(node.depth))
                }
                .contextMenu {
                    Button("Edit…") { labelEdit = .rename(label, account: account.id) }
                    Button { labelEdit = .new(account: account.id, thread: nil, inside: label.name) } label: {
                        account.kind.hasLabels ? Text("New label inside…") : Text("New folder inside…")
                    }
                    Button(role: .destructive) { labelEdit = .delete(label, account: account.id) } label: {
                        account.kind.hasLabels ? Text("Delete label…") : Text("Delete folder…")
                    }
                }
            }
            if isDrawer {
                SidebarRow(icon: .plus, title: account.kind.hasLabels ? Text("New label") : Text("New folder")) {
                    labelEdit = .new(account: account.id, thread: nil)
                }
            }
        }
        ForEach(app.sharedMailboxes(account.id)) { mailbox in
            // Folds of its own: its folders may be called what the account's are.
            let owner = "\(account.id)/\(mailbox.id)"
            let names = Set(mailbox.folders.map(\.label.name))
            header("SHARED · \(mailbox.name.uppercased())")
            ForEach(mailbox.places) { folder in
                let key = ListingKey(account: account.id, mailbox: .label(id: folder.id))
                SidebarRow(
                    icon: folder.role?.icon ?? .tag, title: Text(verbatim: folder.title), count: app.count(folder, in: account.id),
                    isSelected: list == .listing(key)
                ) {
                    list = .listing(key)
                }
            }
            ForEach(mailbox.folders.filter { !isDrawer || !LabelFolds.isHidden($0, in: owner, among: names, folds) }) { node in
                let key = ListingKey(account: account.id, mailbox: .label(id: node.id))
                SidebarRow(
                    title: Text(verbatim: node.own), count: app.count(.label(id: node.id), in: account.id),
                    isSelected: list == .listing(key), fold: fold(node, in: owner)
                ) {
                    list = .listing(key)
                } leading: {
                    Icon(.tag).foregroundStyle(node.tint)
                        .padding(.leading, 22 * CGFloat(node.depth))
                }
            }
        }
    }

    /// The drawer's labels fold, as a Duo's Mailboxes' do.
    private func fold(_ node: LabelTree.Node, in owner: String) -> SidebarFold? {
        guard isDrawer, node.hasInside else { return nil }
        let name = node.label.name
        return SidebarFold(isFolded: LabelFolds.isFolded(name, in: owner, folds)) {
            withAnimation(.smooth(duration: 0.25)) { folds = LabelFolds.toggled(name, in: owner, folds) }
        }
    }

    /// The inbox, or one of its split inbox categories.
    private func inbox(_ category: SplitCategory?, icon: HiTechCloudMailIcon, title: Text) -> some View {
        SidebarRow(
            icon: icon, title: title, count: app.unreadCount(category),
            isSelected: list == .inbox && app.shownSplit == category
        ) {
            list = .inbox
            Task { await app.selectSplit(category) }
        }
    }

    private func row(_ mailbox: Mailbox, key: ListingKey, count: Int) -> some View {
        SidebarRow(
            icon: mailbox.icon, title: mailbox.title.map { Text($0) } ?? Text(verbatim: ""), count: count,
            isSelected: list == .listing(key)
        ) {
            list = .listing(key)
        }
    }

    /// The Send later messages, after Snoozed, only while something waits.
    @ViewBuilder
    private func scheduled(_ scheduled: ScheduledList) -> some View {
        let count = app.scheduled(in: scheduled).count
        if count > 0 {
            SidebarRow(icon: .clockArrowUp, title: Text("Scheduled"), count: count, isSelected: list == .scheduled(scheduled)) {
                list = .scheduled(scheduled)
            }
        }
    }

    private func header(_ title: LocalizedStringKey) -> some View {
        SectionHeader(title, color: .textTertiary)
            .padding(.leading, 8)
            .padding(.top, 14)
            .padding(.bottom, 4)
    }
}
