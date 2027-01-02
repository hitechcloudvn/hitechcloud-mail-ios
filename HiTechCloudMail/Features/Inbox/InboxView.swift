import SwiftUI

/// 02 · Inbox on the phone: every account's inbox or one account's (a Gmail account's split by
/// category), newest first, every thread or only the unread ones (the Filter); Inbox zero when
/// it is empty.
struct InboxView: View {
    @Environment(AppModel.self) private var app
    // MARK: Reading
    /// Gatekeeper and the window's open conversation, kept when the adaptive layout changes.
    @Binding var path: [MailboxNavigation.MailboxPage]
    /// No strip over a bare Inbox zero (the iPhone Duo's cover, `inboxZeroIsBare`).
    @Environment(\.inboxZeroIsBare) private var zeroIsBare
    @State private var scroll = ScrollPosition(edge: .top)
    /// How far the list is pulled down: Inbox zero's words come down with it.
    @State private var pulled: CGFloat = 0
    /// Counts the times a notification or link asked for the thread the path has already, while
    /// its page had gone on to another one (`ThreadReader`): the page starts over on it.
    @State private var reopened = 0

    var body: some View {
        PhoneListStack(key: app.inboxKey, pages: $path, source: .inbox, reopened: reopened) { list }
            // A tapped notification opens its thread here, as a tap on its row does.
            .onChange(of: app.notifiedThread, initial: true) { _, notified in
                guard let notified else { return }
                if path.last == .thread(notified.id), app.steppedThread?.from == notified.id { reopened += 1 }
                path = [.thread(notified.id)]
                app.notifiedThread = nil
                #if DEBUG
                // `-CloseThread YES` (with `-OpenThread first`): back to the Inbox a moment
                // later, as Back would, for checking the transition both ways.
                if DemoLaunch.bool("CloseThread") {
                    Task {
                        try? await Task.sleep(for: .seconds(2.5))
                        if !path.isEmpty { path.removeLast() }
                    }
                }
                #endif
            }
            // Another Space's mail, or another account's, starts at its newest.
            .onChange(of: app.activeSpace) { scroll.scrollTo(edge: .top) }
            // So does another box: the strip chooses it from anywhere in the list.
            .onChange(of: app.inboxKey) { scroll.scrollTo(edge: .top) }
    }

    private var list: some View {
        let threads = app.inboxThreads
        let shown = app.inboxFilter.apply(threads)
        let listing = app.inboxListing
        let toSignIn = app.inboxAccountsToSignIn
        // In a category the strip stays: it is the way back to the whole inbox.
        let hasStrip = app.inboxHasSplit && (toSignIn.isEmpty || app.shownSplit != nil) && !(zeroIsBare && app.isWholeInboxZero)
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if hasStrip { CategoryStripRoom() }
                InboxListTitle()
                if toSignIn.isEmpty {
                    SignedOutCard(key: app.inboxKey)
                    GatekeeperLine(key: app.inboxKey, overZero: threads.isEmpty && listing?.isListed == true)
                }
                if !toSignIn.isEmpty {
                    SignInList(
                        accounts: toSignIn, starts: { app.reconnecting = toSignIn.map(\.id) },
                        open: app.canOpenInbox ? { withAnimation(.smooth(duration: 0.3)) { app.reconnecting = [] } } : nil
                    )
                    .transition(.opacity)
                } else if !threads.isEmpty {
                    // All or Unread is chosen under More (`InboxToolbar`).
                    VStack(alignment: .leading, spacing: 0) {
                        if shown.isEmpty { NoUnreadMail() }
                        ThreadSections(threads: shown, more: app.inboxKey)
                    }
                    .overlay(alignment: .topTrailing) { if hasStrip { UnreadLine() } }
                } else if listing?.isListed == true {
                    // Inbox zero fills the screen behind the bar and the strip (below).
                    EmptyView()
                } else if app.isInEmptySpace, let space = app.shownSpace {
                    // MARK: Spaces: a Space with no account has no inbox yet.
                    EmptySpaceView(space: space)
                        .padding(.horizontal, FloatingChrome.margin)
                        .padding(.top, 12)
                } else if listing?.isUnavailable == true {
                    MessagesUnavailable { await app.refreshInbox() }
                } else {
                    // Rows' shapes while the first page comes, then the rows over them.
                    LoadingRows()
                        .padding(.top, 4)
                        .transition(.opacity)
                }
            }
            // Keep the scroll view as wide as the screen even without rows.
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollPosition($scroll)
        .wakesListEnd()
        // MARK: Selection: its actions take the search bar's place (`PhoneSelectionBar`).
        .selectsThreads(in: app.inboxKey, sitsOnTabBar: false)
        .animation(.smooth(duration: 0.3), value: threads.isEmpty)
        .pullToRefresh(pulled: $pulled) { await app.refreshInboxCountingNew() }
        .scrollEdgeEffectStyle(.soft, for: .bottom)
        .scrolledBarBlur(firms: !hasStrip)
        .categoryStrip(isShown: hasStrip)
        .senderGroupAlerts(app.inboxKey)
        // The whole screen, also with nothing in the list (no strip over Inbox zero),
        // so Inbox zero behind it is laid out on the screen.
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            if threads.isEmpty, listing?.isListed == true, toSignIn.isEmpty {
                InboxZeroView(pull: pulled)
            } else {
                Color.bgList
                    .ignoresSafeArea()
            }
        }
        .navigationTitle("Inbox")
        .toolbarTitleDisplayMode(.inline)
    }
}

/// The Inbox's line under the search bar: All inboxes, the account's Inbox or the category,
/// with what waits while offline in amber (14 · Offline), else whose inbox it is.
private struct InboxListTitle: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        PhoneListTitle(
            title: title, note: note, noteColor: app.connectionSubtitle == nil ? .textTertiary : .accentAmber,
            hidesMore: app.isSelecting(in: app.inboxKey)
        ) {
            InboxToolbar.MoreItems()
        }
    }

    private var title: Text {
        if let category = app.shownSplit { return Text(category.title) }
        return app.isInboxMerged ? Text("All inboxes") : Text("Inbox")
    }

    private var note: Text? {
        if let subtitle = app.connectionSubtitle { return Text(verbatim: subtitle) }
        if app.isInboxMerged { return app.shownSplit == nil ? nil : Text("All inboxes") }
        guard app.spaceAccounts.count > 1, let account = app.account else { return nil }
        return Text(verbatim: account.name)
    }
}

#Preview {
    AdaptiveRoot().environment(AppModel.sample())
}
