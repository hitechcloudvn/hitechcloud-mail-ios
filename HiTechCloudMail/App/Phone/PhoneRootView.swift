import SwiftUI

/// The iPhone, and an upright iPhone Duo's open screen: one list at a time, the whole width,
/// under a search bar whose menu glyph opens the drawer of mailboxes (`PhoneDrawer`). What it
/// lists is the drawer's choice (`MailboxNavigation.list`): the Inbox, a mailbox, Scheduled or
/// the templates, each in a stack of its own.
struct PhoneRootView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.usesDuoSideReaderToolbar) private var usesDuoSideReaderToolbar
    @Binding var navigation: MailboxNavigation
    /// The open iPhone Duo's portrait: its empty navigation bar can collapse, so the pages
    /// keep the search bar's room themselves.
    var reservesHeaderSpace = false
    @State private var drawer = PhoneDrawerState()
    /// The window's width, safe areas included: wider than any iPhone on the Duo's cover.
    @State private var windowWidth: CGFloat?
    @State private var toastAlignment = ToastAlignment()
    @State private var toastTop: CGFloat?
    /// An open thread shows the toast over its own bar.
    @State private var toastHost = ThreadToastHost()

    var body: some View {
        page
            // MARK: Sending
            // Notices (sending, undo) at the foot of the page, the Compose button over them.
            .safeAreaInset(edge: .bottom) { notices }
            .animation(.smooth(duration: 0.25), value: app.windowToasts)
            .environment(\.threadToastHost, toastHost)
            .environment(\.inboxZeroToastTop, app.windowToasts.isEmpty || toastHost.isShown ? nil : toastTop)
            // The iPhone Duo's cover (wider than any iPhone): a bare Inbox zero.
            .environment(\.inboxZeroIsBare, (windowWidth ?? 0) > DuoPosture.widestPhoneWidth)
            .environment(\.isPhoneLayout, true)
            .environment(\.phoneHeaderReservesSpace, reservesHeaderSpace || usesDuoSideReaderToolbar)
            .environment(drawer)
            .accessibilityHidden(drawer.isOpen)
            .overlay { PhoneDrawer(drawer: drawer, list: list) }
            .onWindowSizeChange { windowWidth = $0.width }
            .onGeometryChange(for: ToastAlignment.self) { proxy in
                .window(leadingInset: proxy.safeAreaInsets.leading, trailingInset: proxy.safeAreaInsets.trailing)
            } action: { toastAlignment = $0 }
            .onAppear(perform: arrive)
            // Another account shown, or all of them: the same mailbox of theirs, and a group left
            // open in the Inbox goes.
            .onChange(of: scope) {
                let followed = app.followed(navigation.list)
                if followed != navigation.list { navigation.list = followed }
            }
            .onChange(of: app.inboxKey) { _, key in navigation.leaveInboxGroup(for: key) }
            // The label listed was deleted.
            .onChange(of: app.isGone(navigation.list)) { _, isGone in
                if isGone { navigation.list = .inbox }
            }
            // Another Space shown: a mailbox left open in the one before is not its own.
            .onChange(of: app.activeSpace) { before, _ in
                guard !before.isEmpty else { return }
                app.endSelecting()
                navigation.mailboxPath = []
                navigation.tab = .inbox
            }
            // A tapped notification's thread opens in the Inbox (`InboxView` pushes it), also
            // when the tap started the app and the list is only now on screen.
            .onChange(of: app.notifiedThread, initial: true) { _, notified in
                guard notified != nil else { return }
                navigation.tab = .inbox
                close()
            }
            #if DEBUG
            .task { await demoLaunch() }
            #endif
    }

    @ViewBuilder private var page: some View {
        switch navigation.list {
        case .inbox:
            InboxView(path: $navigation.inboxPages)
        case .listing(let key):
            MailboxListView(key: key, phonePath: $navigation.mailboxPages)
                .id(key)
        case .scheduled(let scheduled):
            PhoneListStack(key: nil, pages: .constant([])) { ScheduledView(list: scheduled) }
                .id(scheduled)
        case .templates:
            PhoneListStack(key: nil, pages: .constant([])) { TemplatesView() }
        }
    }

    private var notices: some View {
        VStack(spacing: 0) {
            // MARK: First sync
            // Where the toast sits, while none is up; an open thread has mail, so not over
            // its bar.
            if app.windowToasts.isEmpty, !toastHost.isShown {
                FirstSyncNotice(key: app.inboxKey, bottomGap: Self.noticeGap)
            }
            // A thread shows it over its own bar instead (`ThreadToastHost`).
            if !app.windowToasts.isEmpty, !toastHost.isShown {
                ToastStack(bottomGap: Self.noticeGap)
                    // Centred on the window (the Duo's cover), only here: the toasts over a
                    // thread's bar stay centred on that bar.
                    .environment(\.toastAlignment, toastAlignment)
                    .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minY } action: { toastTop = $0 }
            }
        }
    }

    /// Under a notice, over the bottom safe area.
    private static let noticeGap: CGFloat = 8

    // MARK: The list

    /// Whose mail shows: one account's, or (nil) every account's.
    private var scope: Account.ID? { app.showsEveryAccount ? nil : app.accountID }

    /// What the drawer has picked. Every account's inbox is the Inbox, merged: it keeps its
    /// strip of categories. Picking any row (the current one too) closes the drawer.
    private var list: Binding<ListChoice> {
        Binding {
            navigation.list == .inbox && app.isInboxMerged ? .listing(.allInboxes) : navigation.list
        } set: { picked in
            app.endSelecting()
            show(picked)
            close()
        }
    }

    private func show(_ picked: ListChoice) {
        switch picked {
        case .inbox:
            navigation.list = .inbox
        case .listing(.allInboxes):
            app.showAccount(nil)
            navigation.list = .inbox
        case .listing, .scheduled, .templates:
            navigation.list = picked
        }
    }

    private func close() {
        withAnimation(PhoneDrawerState.animation(reduceMotion: reduceMotion)) { drawer.close() }
    }

    /// Here from the start, or from the wider layouts: their All inboxes is the merged Inbox.
    private func arrive() {
        // The Inbox lists every account's mail, or one account's, as the drawer says
        // (`inboxFollowsMailboxes`, set by `AdaptiveRoot`).
        app.inboxMergesAccounts = true
        if navigation.list == .listing(.allInboxes) {
            let thread = navigation.readerThread
            show(.listing(.allInboxes))
            navigation.inboxThread = thread
        }
        // No list was picked in Mailboxes, which is a page of the wider layouts only.
        if navigation.tab == .mailboxes, navigation.mailboxPath.isEmpty { navigation.tab = .inbox }
    }

    // MARK: Demo launch

    #if DEBUG
    /// The demo launch's `-Drawer YES` (the drawer open) and `-Mailbox
    /// drafts|sent|trash|spam|scheduled|templates`: a mailbox of the work account, or that
    /// page, for screenshots; `-DraftEdit draft-launch` then edits that draft and closes it, as
    /// a person would.
    private func demoLaunch() async {
        if DemoLaunch.bool("Drawer") {
            try? await Task.sleep(for: .seconds(1))
            drawer.open()
        }
        let account = SampleData.work.id
        let demo: [String: ListChoice] = [
            "drafts": .listing(ListingKey(account: account, mailbox: .drafts)),
            "sent": .listing(ListingKey(account: account, mailbox: .sent)),
            "trash": .listing(ListingKey(account: account, mailbox: .trash)),
            "spam": .listing(ListingKey(account: account, mailbox: .spam)),
            "scheduled": .scheduled(ScheduledList(account: account)),
            "templates": .templates,
        ]
        guard let name = DemoLaunch.string("Mailbox"), let picked = demo[name], navigation.list == .inbox else { return }
        if name == "scheduled" {
            let now = Date.now.milliseconds
            for (draft, hours) in [("draft-launch", Int64(1)), ("draft-audit", 26)] {
                guard let message = SampleData.draft(draft).map({ app.asSaved($0, account: account) }) else { continue }
                _ = await app.engine(for: account) {
                    try $0.scheduleSend(accountId: account, message: message, draftId: draft, atMs: now + hours * 3_600_000)
                }
            }
            await app.loadScheduled(account)
        }
        show(picked)
        guard let thread = DemoLaunch.string("DraftEdit") else { return }
        try? await Task.sleep(for: .seconds(1))
        await app.openDraft(thread: MailThread.ID(account: account, thread: thread))
        guard let composer = app.composer else { return }
        try? await Task.sleep(for: .seconds(1))
        // The text part as the editor would have it, before the line typed.
        if composer.text.isEmpty, let start = SampleData.draft(thread) { composer.text = DraftPreview.ownPart(start.body) }
        composer.written += "<div>Sending the final numbers tonight.</div>"
        composer.text += "\nSending the final numbers tonight."
        composer.changed()
        app.close(composer)
    }
    #endif
}

/// Whether an open thread, or a list's selection bar, shows the window's toast over its
/// own action bar (the toast would sit on the bar otherwise).
@Observable
final class ThreadToastHost {
    fileprivate(set) var isShown = false
    /// The thread (or list) showing it, so one left late never takes it from the next one.
    @ObservationIgnored private var owner: AnyHashable?

    func show(by owner: some Hashable) {
        self.owner = AnyHashable(owner)
        if !isShown { isShown = true }
    }

    func leave(by owner: some Hashable) {
        guard self.owner == AnyHashable(owner) else { return }
        self.owner = nil
        isShown = false
    }
}

extension EnvironmentValues {
    /// Where an open thread takes over the window's toast (`ThreadToastHost`); nil where the
    /// layout shows it itself.
    @Entry var threadToastHost: ThreadToastHost?
    /// The iPhone's layout (`PhoneRootView`), and Search over it: the search bar with the
    /// drawer, a thread's actions in its top bar, and Reply and Forward under it.
    @Entry var isPhoneLayout = false
    /// The pages keep the search bar's room themselves (`InboxHeader.reservesSpace`).
    @Entry var phoneHeaderReservesSpace = false
}
