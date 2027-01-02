import SwiftUI
import UIKit

/// The signed-in app, laid out for the window's width (`AppLayout`): one full-width
/// list or thread on an iPhone and an upright iPhone Duo (`PhoneRootView`), and the split layouts on
/// wider windows.
struct AdaptiveRoot: View {
    @Environment(AppModel.self) private var app
    @State private var window: Window?
    /// Search's toasts, shown over a thread opened from it (the list's host is under Search).
    @State private var searchToasts = ThreadToastHost()
    @State private var navigation = MailboxNavigation(
        tab: DemoLaunch.string("Tab") == "mailboxes" ? .mailboxes : .inbox,
        inboxThread: DemoLaunch.string("Open").map { MailThread.ID(account: SampleData.work.id, thread: $0) }
    )

    var body: some View {
        @Bindable var app = app
        Group {
            if let window {
                switch AppLayout(width: window.width) {
                case .compact: PhoneRootView(navigation: $navigation)
                case .duo:
                    if DuoPosture.usesSinglePanePortrait(window: window.size, isPhone: isPhone) {
                        PhoneRootView(navigation: $navigation, reservesHeaderSpace: true)
                            .environment(\.horizontalSizeClass, .compact)
                    } else {
                        DuoSplitView(navigation: $navigation)
                    }
                case .regular: RegularSplitView(navigation: $navigation)
                }
            } else {
                Color.bgList.ignoresSafeArea()
            }
        }
        // Search is an app-wide action, even with an empty inbox or when the layout changes.
        // Its own toast host: a thread opened from it shows the toast (Undo send) over its
        // action bar, as one opened from a list does (`ThreadToastHost`). The iPhone's fills
        // the screen, the iPad's is a sheet.
        .sheet(isPresented: isPhone ? .constant(false) : $app.isSearching) {
            SearchView()
                .environment(\.threadToastHost, searchToasts)
                .environment(\.isPhoneLayout, window.map { AppLayout(width: $0.width) == .compact } ?? false)
        }
        .fullScreenCover(isPresented: isPhone ? $app.isSearching : .constant(false)) {
            SearchView()
                .environment(\.threadToastHost, searchToasts)
                .environment(\.isPhoneLayout, true)
        }
        .environment(\.usesDuoSideReaderToolbar, window.map {
            DuoPosture.usesVerticalReaderToolbar(
                window: CGSize(width: $0.width, height: $0.height), sideInset: $0.sideInset,
                isPhone: isPhone
            )
        } ?? false)
        .environment(\.showsDuoInboxListActions, window.map {
            DuoPosture.isUnfoldedPhone(
                window: CGSize(width: $0.width, height: $0.height),
                isPhone: isPhone
            )
        } ?? false)
        // The Duo can put its status indicators beside the content, leaving no top inset.
        // The Duo's tab and navigation stacks can lay their bars at the window's top
        // despite added safe-area padding. Reserve real layout space for the missing inset.
        .padding(.top, max(0, FloatingChrome.margin - (window?.topInset ?? FloatingChrome.margin)))
        .background(Color.bgList.ignoresSafeArea())
        .onGeometryChange(for: Window.self) { proxy in
            Window(
                width: proxy.size.width + proxy.safeAreaInsets.leading + proxy.safeAreaInsets.trailing,
                height: proxy.size.height + proxy.safeAreaInsets.top + proxy.safeAreaInsets.bottom,
                sideInset: max(proxy.safeAreaInsets.leading, proxy.safeAreaInsets.trailing),
                topInset: proxy.safeAreaInsets.top
            )
        } action: { measured in
            // On the first regular-width layout, restore the account scope as before.
            if window == nil {
                // The iPhone opens on every account's mail; the wider layouts, where they were.
                let portrait = DuoPosture.usesSinglePanePortrait(window: measured.size, isPhone: isPhone)
                let layout = AppLayout(width: measured.width)
                if layout == .compact || portrait {
                    if DemoLaunch.string("EveryAccount") == nil { app.showsEveryAccount = app.spaceAccounts.count > 1 }
                } else if layout == .regular, app.showsEveryAccount {
                    navigation.list = .listing(.allInboxes)
                }
            }
            // The phone's Inbox shows the account picked in its drawer, or all of them. Before its
            // layout comes up, and as another takes over.
            let showsPhone = AppLayout(width: measured.width) == .compact
                || DuoPosture.usesSinglePanePortrait(window: measured.size, isPhone: isPhone)
            if app.inboxFollowsMailboxes != showsPhone {
                let every = app.showsEveryAccount
                app.inboxFollowsMailboxes = showsPhone
                // A screenshot's `-EveryAccount` keeps what it asks for.
                if DemoLaunch.string("EveryAccount") != nil { app.showsEveryAccount = every }
            }
            // Another layout takes over: it opens the thread that was on screen.
            if let window, AppLayout(width: window.width) != AppLayout(width: measured.width),
               let stepped = app.steppedThread, navigation.readerThread == stepped.from {
                navigation.readerThread = stepped.to
            }
            window = measured
        }
    }

    private var isPhone: Bool { UIDevice.current.userInterfaceIdiom == .phone }

    private nonisolated struct Window: Equatable, Sendable {
        let width: CGFloat
        let height: CGFloat
        let sideInset: CGFloat
        let topInset: CGFloat
        var size: CGSize { CGSize(width: width, height: height) }
    }
}
