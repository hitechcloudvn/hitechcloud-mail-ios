import SwiftUI

/// Settings › Lists and swipes: two sample rows, drawn and swiped as a list's own, one open to
/// the right and one to the left. Tapping an action changes it; swiping a row tries it, on
/// the sample alone. VoiceOver leaves it out: the rows under it say and set the same.
struct SwipePreview: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @AppStorage(Swipes.Key.right) private var right = Swipes.standard.right
    @AppStorage(Swipes.Key.left) private var left = Swipes.standard.left
    @AppStorage(Swipes.Key.leftFull) private var leftFull = Swipes.standard.leftFull
    /// What the last action tried does, in place of how to use the preview.
    @State private var said: LocalizedStringKey?
    /// The samples whose unread dot or star was changed by trying it.
    @State private var isUnread = [true, false]
    @State private var isStarred = [false, false]
    @State private var openRows: [String?] = [nil, nil]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(spacing: 0) {
                row(0, rest: .leading)
                row(1, rest: .trailing)
            }
            .environment(\.listsEveryAccount, app.accounts.count > 1)
            .background(Color.bgList)
            .clipShape(.rect(cornerRadius: 18))
            .overlay(RoundedRectangle(cornerRadius: 18).strokeBorder(Color.borderSubtle))
            // Two lines from the start, so what is said never moves the choices under it.
            Text(said ?? "Tap an action to change it. Swipe an email to try it.")
                .hitechcloudmailText(.footnote)
                .foregroundStyle(Color.textSecondary)
                .lineLimit(dynamicTypeSize.isAccessibilitySize ? 4 : 2, reservesSpace: true)
                .padding(.horizontal, 4)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityHidden(true)
        .onChange(of: swipes) { said = nil }
    }

    private var swipes: Swipes { Swipes(right: right, left: left, leftFull: leftFull) }

    private func row(_ index: Int, rest: HorizontalEdge) -> some View {
        ThreadRow(thread: thread(index), tapsStar: false)
            .swipeRow(
                id: "\(index)", openRow: $openRows[index],
                leading: actions(index, towardsRight: true), trailing: actions(index, towardsRight: false),
                fullSwipeLeading: true, fullSwipeTrailing: true, rest: rest
            )
    }

    // MARK: Actions

    /// The buttons a list would show, saying what they do instead of doing it.
    private func actions(_ index: Int, towardsRight: Bool) -> [SwipeAction] {
        let kinds = swipes.buttons(towardsRight: towardsRight, in: .inbox, isUnread: isUnread[index], isStarred: isStarred[index])
        return kinds.enumerated().map { place, kind in
            var action = ThreadSwipes.action(kind, id: thread(index).id, app: app, snooze: {}, deleteForever: {})
            action.run = { tried(kind, index) }
            // A sample stays: Done and Trash spring it back as the others do.
            action.leaves = false
            // The outermost to the left is the full swipe's, alone when both are the same.
            let choice = towardsRight ? $right : place == kinds.count - 1 && leftFull != .none ? $leftFull : $left
            action.menu = AnyView(SwipeChoicePicker(title: Text(action.title), selection: choice))
            return action
        }
    }

    private func tried(_ kind: SwipeButtonKind, _ index: Int) {
        withAnimation(.smooth) {
            switch kind {
            case .done, .moveToInbox: said = "Done: the email leaves your inbox."
            case .snooze: said = "Snooze: you choose when the email comes back."
            case .trash, .deleteForever: said = "Trash: the email moves to Trash."
            case .read, .unread:
                said = "Read: the email is marked as read, or as unread if it already was."
                isUnread[index].toggle()
            case .star, .unstar:
                said = "Star: the email is starred, or no longer is."
                isStarred[index].toggle()
            }
        }
    }

    // MARK: Samples

    /// A sample row's email, of one of the accounts so a list of several names it. Its sender
    /// has no address: no picture is looked up.
    private func thread(_ index: Int) -> MailThread {
        let accounts = app.accounts
        let account = accounts.isEmpty ? "" : accounts[index % accounts.count].id
        let isFirst = index == 0
        return MailThread(
            id: .init(account: account, thread: "swipe-preview-\(index)"),
            subject: isFirst
                ? String(localized: "Kitchen quote", comment: "Settings › Lists and swipes: a sample email's subject.")
                : String(localized: "Thursday’s meeting", comment: "Settings › Lists and swipes: a sample email's subject."),
            sender: Person(name: isFirst ? "Ana Petrović" : "Jonah Reed", email: ""),
            snippet: isFirst
                ? String(localized: "Here is the quote with your changes.", comment: "Settings › Lists and swipes: how a sample email starts.")
                : String(localized: "Could we meet an hour later?", comment: "Settings › Lists and swipes: how a sample email starts."),
            date: Calendar.current.date(bySettingHour: isFirst ? 9 : 8, minute: isFirst ? 41 : 30, second: 0, of: .now) ?? .now,
            messageCount: app.preferences.conversations ? 3 - index : 1,
            isUnread: isUnread[index], isStarred: isStarred[index]
        )
    }
}
