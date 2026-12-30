import SwiftUI

/// 02 · Inbox on the phone: every account's inbox or one account's (a Gmail account's split by
/// category), newest first, every thread or only the unread ones (the Filter); Inbox zero when
/// it is empty.
struct InboxView: View {
    @Environment(AppModel.self) private var app
    // MARK: Reading
    /// Gatekeeper and the window's open conversation, kept when the adaptive layout changes.
    @Binding var path: [MailboxNavigation.MailboxPage]
    /// No chips over a bare Inbox zero (the iPhone Duo's cover, `inboxZeroIsBare`).
    @Environment(\.inboxZeroIsBare) private var zeroIsBare
    @State private var scroll = ScrollPosition(edge: .top)
    /// How far the list is pulled down: Inbox zero's words come down with it.
    @State private var pulled: CGFloat = 0

    var body: some View {
        PhoneListStack(key: app.inboxKey, pages: $path) { list }
            // A tapped notification opens its thread here, as a tap on its row does.
            .onChange(of: app.notifiedThread, initial: true) { _, notified in
                guard let notified else { return }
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
            .onChange(of: app.inboxKey) { scroll.scrollTo(edge: .top) }
    }

    private var list: some View {
        let threads = app.inboxThreads
        let shown = app.inboxFilter.apply(threads)
        let listing = app.inboxListing
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                InboxListTitle()
                if app.inboxHasSplit, !(zeroIsBare && app.isWholeInboxZero) {
                    SplitChips()
                        .padding(.top, 4)
                        .padding(.bottom, 12)
                }
                GatekeeperLine(key: app.inboxKey, overZero: threads.isEmpty && listing?.isListed == true)
                if !threads.isEmpty {
                    if shown.isEmpty {
                        // All or Unread is chosen under More (`InboxToolbar`).
                        Text("No unread mail")
                            .hitechcloudmailText(.footnote)
                            .foregroundStyle(Color.textTertiary)
                            .frame(maxWidth: .infinity)
                            .padding(.top, 40)
                    }
                    ThreadSections(threads: shown)
                    if listing?.nextPage != nil {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                            .padding(.bottom, 24)
                            .task { await app.loadMoreInbox() }
                    }
                } else if listing?.isListed == true {
                    // Inbox zero fills the screen behind the bar and chips (below).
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
            // Keep the scroll view as wide as the screen even without rows or chips.
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollPosition($scroll)
        // MARK: Selection: its actions take the search bar's place (`PhoneSelectionBar`).
        .selectsThreads(in: app.inboxKey, sitsOnTabBar: false)
        .animation(.smooth(duration: 0.3), value: threads.isEmpty)
        .pullToRefresh(pulled: $pulled) { await app.refreshInboxCountingNew() }
        .scrollEdgeEffectStyle(.soft, for: .bottom)
        .scrolledBarBlur()
        // The whole screen, also with nothing in the list (no chips over Inbox zero),
        // so Inbox zero behind it is laid out on the screen.
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            if threads.isEmpty, listing?.isListed == true {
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
