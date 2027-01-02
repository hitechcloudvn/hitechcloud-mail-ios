import SwiftUI

/// One of the phone's lists with its stack: the search bar over it (`PhoneHeaderRow`), the
/// Compose button at its foot, the edge that opens the drawer, and the threads, sender groups
/// and Gatekeeper it pushes.
struct PhoneListStack<Page: View>: View {
    /// The mailbox listed, which rows are picked and people wait in; nil for Scheduled and the
    /// templates.
    let key: ListingKey?
    @Binding var pages: [MailboxNavigation.MailboxPage]
    /// The list an open thread's arrows go through (`ThreadReader`); nil where none opens.
    var source: ListChoice?
    /// Changes when an open thread's page is to start over on its first one.
    var reopened = 0
    @ViewBuilder let list: Page
    @Environment(AppModel.self) private var app
    @Environment(PhoneDrawerState.self) private var drawer: PhoneDrawerState?
    @Environment(\.phoneHeaderReservesSpace) private var reservesSpace
    @Environment(\.usesDuoSideReaderToolbar) private var usesDuoSideReaderToolbar
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// The row over the stack, morphing between the list's search bar and a thread's actions.
    @State private var header = InboxHeader()
    /// What the actions on the picked threads open, shared by the row and the list.
    @State private var desk = SelectionDesk()

    var body: some View {
        let selecting = app.isSelecting(in: key)
        NavigationStack(path: $pages) {
            list
                .composesFromHere(isHidden: selecting)
                .opensDrawer(pages.isEmpty && !selecting)
                .inboxHeader(.list)
                .navigationDestination(for: MailboxNavigation.MailboxPage.self) { page in
                    switch page {
                    case .thread(let id):
                        let asks = pages.contains(.gatekeeper)
                        ThreadReader(id: id, source: asks ? nil : source.map { .list($0) })
                            .id(reopened)
                            .environment(\.asksAboutSender, asks)
                    case .gatekeeper: GatekeeperView(key: key).inboxHeader(.gatekeeper)
                    case .senderGroup(let ref): SenderGroupView(ref: ref)
                    case .mailbox, .scheduled, .templates: EmptyView()
                    }
                }
        }
        .environment(\.pushesMailboxPages, true)
        .environment(\.gatekeeper, GatekeeperPlace(key: key, pages: $pages))
        .environment(header)
        .environment(desk)
        // Drawn over the stack, so on a push its glass stays in place and morphs into the
        // thread's (see `InboxHeader`). The Duo's cover has a thread's actions at its side.
        .overlay(alignment: .top) {
            if !usesDuoSideReaderToolbar || pages.isEmpty {
                PhoneHeaderRow(header: header, desk: desk, isSelecting: selecting) {
                    withAnimation(PhoneDrawerState.animation(reduceMotion: reduceMotion)) { drawer?.open() }
                } back: {
                    if !pages.isEmpty { pages.removeLast() }
                }
                // Before the page under it, as a bar's items are.
                .accessibilitySortPriority(1)
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { header.reservedHeight = $0 }
            }
        }
        .animation(.smooth(duration: 0.25), value: selecting)
        .onChange(of: reservesSpace, initial: true) { _, reserves in header.reservesSpace = reserves }
    }
}

/// The phone's row over a list's stack: the search bar, or while threads are picked, what can
/// be done to them; over a thread, Back and its actions.
struct PhoneHeaderRow: View {
    let header: InboxHeader
    let desk: SelectionDesk
    let isSelecting: Bool
    let openDrawer: () -> Void
    let back: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            switch header.shown {
            case .list where isSelecting, .senderGroup where isSelecting:
                PhoneSelectionBar(desk: desk).transition(.opacity)
            case .list:
                PhoneSearchBar(openDrawer: openDrawer).transition(transition)
            case .thread(let id):
                threadActions(id).transition(transition)
            case .gatekeeper:
                titled(Text("Gatekeeper")).transition(transition)
            case .senderGroup(let name, let spoken):
                titled(Text(verbatim: name).accessibilityLabel(Text(verbatim: spoken))).transition(transition)
            }
        }
        .frame(height: FloatingChrome.itemSize)
        // Level with the bar's items: under the status bar, inside the screen's margins.
        .padding(.horizontal, FloatingChrome.margin)
        // The bar keeps its height, so what is in it grows only so far.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .tint(Color.textPrimary)
        .accessibilityElement(children: .contain)
    }

    private var transition: AnyTransition {
        reduceMotion ? .opacity : AnyTransition(.blurReplace)
    }

    private func threadActions(_ id: MailThread.ID) -> some View {
        HStack(spacing: 0) {
            GlassIconButton(icon: .back, label: "Back", action: back)
            Spacer(minLength: FloatingChrome.titleGap)
            if let bar = header.bar(for: id) {
                // Its arrows, then its actions, each on a glass of its own (`ThreadView`).
                HStack(spacing: FloatingChrome.itemGap) {
                    bar.first
                    bar.second
                }
                .id(id)
            }
        }
    }

    /// Back and a title: Gatekeeper's, or an open group's.
    private func titled(_ title: Text) -> some View {
        HStack(spacing: FloatingChrome.titleGap) {
            GlassIconButton(icon: .back, label: "Back", action: back)
            NavTitle(title: title)
                .minimumScaleFactor(0.6)
                .frame(maxWidth: .infinity)
            // Keeps the title in the middle.
            Color.clear.frame(width: FloatingChrome.itemSize, height: FloatingChrome.itemSize)
        }
    }
}

/// The search bar over a list: the menu glyph that opens the drawer, "Search in mail", and the
/// account's picture with its menu.
struct PhoneSearchBar: View {
    let openDrawer: () -> Void
    @Environment(AppModel.self) private var app

    var body: some View {
        SearchBarCapsule {
            Button(action: openDrawer) {
                ChromeIcon(icon: .menu)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text("Mailboxes"))
        } middle: {
            Button { app.isSearching = true } label: {
                Text("Search in mail")
                    .hitechcloudmailText(.body)
                    .foregroundStyle(Color.textSecondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(.isSearchField)
        } trailing: {
            InboxToolbar.Account(glyphSize: 32)
        }
    }
}

/// The rounded bar at the top of the phone's lists: a glyph, the field and what
/// follows it, on one capsule of Liquid Glass.
struct SearchBarCapsule<Leading: View, Middle: View, Trailing: View>: View {
    @ViewBuilder let leading: Leading
    @ViewBuilder let middle: Middle
    @ViewBuilder let trailing: Trailing

    var body: some View {
        HStack(spacing: 4) {
            leading
            middle
            trailing
        }
        .padding(.horizontal, 2)
        .frame(height: FloatingChrome.itemSize)
        .contentShape(.capsule)
        .glassEffect(.regular, in: .capsule)
    }
}

/// The line under the search bar, at the top of the list: what is listed, what waits while
/// offline (or whose mailbox it is), and More. It scrolls away with the list.
struct PhoneListTitle<Items: View>: View {
    let title: Text
    var note: Text?
    var noteColor = Color.textTertiary
    /// More is put away while threads are picked.
    var hidesMore = false
    @ViewBuilder let items: Items

    var body: some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 1) {
                title
                    .hitechcloudmailText(.headline)
                    .foregroundStyle(Color.textPrimary)
                if let note {
                    note
                        .textCase(.uppercase)
                        .hitechcloudmailText(.overline)
                        .foregroundStyle(noteColor)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
            if Items.self != EmptyView.self {
                Menu { items } label: {
                    Icon(.more, size: FloatingChrome.glyphSize)
                        .foregroundStyle(Color.textSecondary)
                        .frame(width: FloatingChrome.itemSize, height: FloatingChrome.itemSize)
                        .contentShape(.circle)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text("More"))
                .opacity(hidesMore ? 0 : 1)
                .disabled(hidesMore)
                .accessibilityHidden(hidesMore)
            }
        }
        .padding(.leading, 20)
        // The glyph ends where the rows' time and star do.
        .padding(.trailing, 20 - (FloatingChrome.itemSize - FloatingChrome.glyphSize) / 2)
        .frame(minHeight: FloatingChrome.itemSize)
        .padding(.top, 4)
    }
}

extension PhoneListTitle where Items == EmptyView {
    init(title: Text) {
        self.init(title: title) { EmptyView() }
    }
}

// MARK: - Compose

extension View {
    /// The Compose button over the foot of this list, whose last row scrolls clear of it.
    fileprivate func composesFromHere(isHidden: Bool) -> some View {
        modifier(ComposesFromHere(isHidden: isHidden))
    }
}

private struct ComposesFromHere: ViewModifier {
    let isHidden: Bool
    @Environment(AppModel.self) private var app
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isExtended = true

    func body(content: Content) -> some View {
        content
            .contentMargins(.bottom, FloatingComposeButton.height + 2 * Self.gap, for: .scrollContent)
            // Told in steps, so a list's small moves leave the button alone.
            .onScrollGeometryChange(for: Int.self) { geometry in
                ComposeButtonScroll.step(
                    offset: geometry.contentOffset.y + geometry.contentInsets.top,
                    most: geometry.contentSize.height + geometry.contentInsets.top + geometry.contentInsets.bottom - geometry.containerSize.height
                )
            } action: { before, now in
                isExtended = ComposeButtonScroll.isExtended(from: before, to: now)
            }
            .overlay(alignment: .bottomTrailing) {
                if !isHidden {
                    FloatingComposeButton(isExtended: isExtended) { Task { await app.compose() } }
                        .padding(.trailing, FloatingChrome.margin)
                        .padding(.bottom, Self.gap)
                        .transition(reduceMotion ? .opacity : .scale(scale: 0.8, anchor: .bottomTrailing).combined(with: .opacity))
                }
            }
    }

    private static let gap: CGFloat = 12
}

/// When the Compose button shows its word: at the top, and as the list scrolls back up.
nonisolated enum ComposeButtonScroll {
    static let distance: CGFloat = 16

    /// How many steps down the list is; what bounces past either end is not scrolling.
    static func step(offset: CGFloat, most: CGFloat) -> Int {
        Int((min(max(offset, 0), max(most, 0)) / distance).rounded(.down))
    }

    static func isExtended(from before: Int, to now: Int) -> Bool {
        now == 0 || now < before
    }
}

/// Compose, floating at the bottom right of a list: the glyph and its word in the accent on
/// Liquid Glass, the glyph alone while the list scrolls down.
struct FloatingComposeButton: View {
    let isExtended: Bool
    let action: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    static let height: CGFloat = 56

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Icon(.compose, size: 22)
                if isExtended {
                    Text("Compose")
                        .hitechcloudmailText(.bodyMedium)
                        .lineLimit(1)
                        .fixedSize()
                        .transition(.opacity)
                }
            }
            .foregroundStyle(Color.onAccent)
            .padding(.horizontal, isExtended ? 20 : 17)
            .frame(height: Self.height)
            .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.tint(Color.accent).interactive(), in: .capsule)
        // With Reduce Motion it changes at once.
        .animation(reduceMotion ? nil : .smooth(duration: 0.25), value: isExtended)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityLabel(Text("Compose"))
    }
}
