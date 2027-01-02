import SwiftUI

/// The kit's Thread Row: the sender's picture, who it names (`RowPeople`), count and label, and
/// the time, then the subject on its own line and a line of the latest message (Subject=Own line), or the subject and the
/// start of the message side by side on one line (Subject=Beside), as Settings › Lists and
/// swipes › Subject on its own line says; the star at the end of the last line. An unread
/// thread has its sender, subject and time in heavier type, the time in the accent. In a list
/// of several accounts, its account and the time are a line above the sender.
struct ThreadRow: View {
    let thread: MailThread
    @Environment(AppModel.self) private var app
    // MARK: Mailboxes
    /// The pill after the sender instead of the first label: "Draft" in Drafts. Nil keeps
    /// the label.
    var pill: (name: String, dot: Color)?
    /// The label whose own list this is: every row has it, so the pill shows the row's
    /// next label instead (or none), as Gmail does.
    var ownLabel: String?
    /// The time shown instead of the thread's (when a snooze or reminder comes back).
    var time: String?
    /// The avatar the row shows when it names no one (the account's, for a draft to no
    /// one yet).
    var placeholder: Person?
    /// In Drafts, a row that names no one says "Draft"; elsewhere "Unknown sender".
    var inDrafts = false
    /// Listed in Sent or Drafts: the account's own copies, which show the user's picture.
    var ownCopies = false
    /// A search result shows the mailbox it is in (`MailThread.place`) in the label's
    /// place, when that is not the inbox, as the Mac's search does.
    var showsPlace = false
    /// The star at its end; off where the mail is only looked at.
    var showsStar = true
    /// A tap on the star changes it; not on Settings' sample rows.
    var tapsStar = true
    /// In a list beside the thread (iPad, Duo): the thread shown there; nil on the iPhone.
    @Environment(\.selectedThread) private var selectedThread
    /// While threads are being selected: whether this one is (`SelectingRow`); nil otherwise.
    @Environment(\.rowCheck) private var check
    /// A list of several accounts: the row says which is its own (Settings › Lists and swipes ›
    /// Account names).
    @Environment(\.listsEveryAccount) private var listsEveryAccount
    @AppStorage(ListLook.accountNamesKey) private var accountNames = ListLook.accountNamesByDefault

    /// Starts selecting with this thread (a tap on the picture); nil where rows are not picked.
    @Environment(\.picksThread) private var picks

    var body: some View {
        let account = namedAccount
        let drop: CGFloat = account == nil ? 0 : Self.avatarDrop
        HStack(alignment: .top, spacing: 12) {
            picture
                .padding(.top, drop)
            VStack(alignment: .leading, spacing: 2) {
                if let account { RowAccountLine(account: account, time: shownTime, isUnread: thread.isUnread) }
                // The pill is left out where the row is too narrow for it (a list beside
                // the thread on an iPhone Duo, a Split View half), rather than squeezed.
                ViewThatFits(in: .horizontal) {
                    header(showsPill: true, showsTime: account == nil)
                    header(showsPill: false, showsTime: account == nil)
                }
                if app.preferences.subjectOwnLine {
                    HStack(spacing: 6) {
                        subject
                        attachment
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    snippet
                        .padding(.trailing, starRoom)
                } else {
                    HStack(spacing: 6) {
                        subject
                            // At most 200 pt, so the start of the message shows after it.
                            .frame(maxWidth: 200, alignment: .leading)
                            .fixedSize(horizontal: true, vertical: false)
                        attachment
                        snippet
                    }
                    .padding(.trailing, starRoom)
                }
            }
            .overlay(alignment: .bottomTrailing) {
                if showsStar {
                    star
                        // Its glyph ends where the time does, level with the last line.
                        .offset(x: Self.starOverhang, y: Self.starOverhang)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background {
            if check == true || (selectedThread != nil && selectedThread == thread.id) {
                RoundedRectangle(cornerRadius: 16).fill(Color.surfaceSelected)
            }
        }
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
        .accessibilityValue(thread.isUnread ? Text(LocalizedStringResource("thread-unread", defaultValue: "Unread", comment: "A list’s row: this one conversation is unread, for VoiceOver, and the short label of the swipe button that marks it so (singular, unlike the filter “Unread”).")) : Text(verbatim: ""))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityActions {
            if check == nil {
                if showsStar { Button(thread.isStarred ? "Remove star" : "Star", action: toggleStar) }
                if let picks { Button("Select") { picks(thread.id) } }
            }
        }
    }

    // MARK: The picture

    /// The sender's picture, or the check over a picked thread. A tap on it picks the thread;
    /// while threads are being picked, the whole row does.
    private var picture: some View {
        ZStack {
            if check == true {
                SelectionCheck(size: Self.avatarSize)
                    .transition(.scale(scale: 0.8).combined(with: .opacity))
            } else {
                avatar
                    .transition(.opacity)
            }
        }
        .overlay {
            if let picks, check == nil {
                Button { picks(thread.id) } label: {
                    Color.clear.contentShape(.rect)
                }
                .buttonStyle(.plain)
                .padding(-Self.pictureReach)
                // The row has it as an action.
                .accessibilityHidden(true)
            }
        }
    }

    @ViewBuilder private var avatar: some View {
        if let people {
            RowFaces(people: people, thread: thread, ownCopies: ownCopies, size: Self.avatarSize)
        } else if let sender = namedSender {
            SenderAvatar(person: sender, authenticity: thread.authenticity, ownCopy: ownCopies, size: Self.avatarSize)
        } else if let placeholder {
            AvatarView(person: placeholder, size: Self.avatarSize)
        }
    }

    // MARK: The star

    /// At the end of the last line, amber when starred: a 44 pt target.
    private var star: some View {
        Button(action: toggleStar) {
            Icon(thread.isStarred ? .starFill : .star, size: Self.starSize)
                .foregroundStyle(thread.isStarred ? Color.accentAmber : Color.textTertiary)
                .frame(width: 44, height: 44)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        // While threads are being picked, a tap anywhere on the row picks it.
        .allowsHitTesting(check == nil && tapsStar)
        // The row has it as an action.
        .accessibilityHidden(true)
    }

    private func toggleStar() {
        Task { await app.toggleStar(thread.id) }
    }

    private static let starSize: CGFloat = 20
    /// The target around the glyph.
    private static let starOverhang: CGFloat = (44 - starSize) / 2
    /// What the last line leaves for the star.
    private var starRoom: CGFloat { showsStar ? Self.starSize + 12 : 0 }

    private static let avatarSize: CGFloat = 40
    /// How far past the picture a tap still picks.
    private static let pictureReach: CGFloat = 6
    /// How much lower the avatar is under the account's line, to stay in the row's middle.
    private static let avatarDrop: CGFloat = 3

    /// The account the row names: in a list of several, unless names are off.
    private var namedAccount: Account? {
        accountNames && listsEveryAccount ? app.account(thread.id.account) : nil
    }

    private var shownTime: String {
        time ?? MailDate.short(thread.snoozedUntil ?? thread.date)
    }

    /// Picked while selecting, else the thread shown beside the list.
    private var isSelected: Bool {
        if let check { return check }
        return selectedThread.flatMap { $0 } == thread.id
    }

    /// The sender, the count, the pill and, unless the account's line has it, the time.
    private func header(showsPill: Bool, showsTime: Bool) -> some View {
        HStack(spacing: 6) {
            names
            if thread.messageCount > 1 {
                Text(thread.messageCount, format: .number)
                    .hitechcloudmailText(.caption)
                    .foregroundStyle(Color.textTertiary)
            }
            if !showsPill {
                if saysDraft { draftMark }
            } else if let pill, !(inDrafts && namedSender == nil && people == nil) {
                // A draft to no one already says "Draft" in place of the sender.
                LabelPill(name: pill.name, dot: pill.dot)
            } else if saysDraft {
                LabelPill(name: String(localized: "Draft"), icon: .draft)
            } else if showsPlace, let place = thread.place, place != .inbox, let title = place.title {
                LabelPill(name: String(localized: title), icon: place.icon)
            } else if let label = thread.labels.first(where: { $0 != ownLabel }) {
                LabelPill(name: label, dot: Color(engineHex: app.labelColor(named: label, in: thread.id.account)) ?? .accent)
            }
            Spacer(minLength: 4)
            if showsTime {
                Text(verbatim: shownTime)
                    .hitechcloudmailText(thread.isUnread ? .footnoteSemibold : .footnote)
                    .foregroundStyle(thread.isUnread ? Color.accent : Color.textTertiary)
            }
        }
    }

    /// Who the row names, and how many more there are.
    @ViewBuilder private var names: some View {
        let people = people
        let more = people?.more ?? 0
        let shown = people?.names(me: String(localized: "Me")) ?? senderName
        Text(verbatim: shown)
            .hitechcloudmailText(thread.isUnread ? .sender : .senderRead)
            .foregroundStyle(Color.textPrimary)
            .lineLimit(1)
            .accessibilityLabel(more > 0 ? Text("\(shown) and \(more) more") : Text(verbatim: shown))
        if more > 0 {
            Text(verbatim: "+\(more)")
                .hitechcloudmailText(.caption)
                .foregroundStyle(Color.textTertiary)
                .fixedSize()
                .accessibilityHidden(true)
        }
    }

    /// The latest message is a draft waiting, said everywhere but in Drafts, where every row is.
    private var saysDraft: Bool {
        thread.isDraft && !inDrafts
    }

    /// The Draft pill's glyph alone, where the row is too narrow for it.
    private var draftMark: some View {
        Icon(.draft, size: 14)
            .foregroundStyle(Color.textTertiary)
            .accessibilityLabel(Text("Draft"))
    }

    private var subject: some View {
        Text(verbatim: thread.shownSubject)
            .hitechcloudmailText(thread.isUnread ? .subheadSemibold : .subhead)
            .foregroundStyle(Color.textPrimary)
            .lineLimit(1)
    }

    /// The paperclip right after the subject, when the thread has files attached.
    @ViewBuilder private var attachment: some View {
        if thread.hasAttachments == true {
            AttachmentPill()
        }
    }

    /// In Drafts, a draft (always the user's own: the row names who it is to) shows only
    /// what was written, not the message it quotes.
    private var snippet: some View {
        Text(verbatim: inDrafts ? DraftPreview.ownPart(thread.snippet) : thread.snippet)
            .hitechcloudmailText(.subhead)
            .foregroundStyle(Color.textTertiary)
            .lineLimit(1)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Everyone the row can name; nil for a row that does not know them.
    private var people: RowPeople? {
        RowPeople(thread, recipients: ownCopies, own: app.account(thread.id.account)?.addresses ?? [])
    }

    /// The sender, unless the row names no one (a draft to no one yet).
    private var namedSender: Person? {
        thread.namesSomeone ? thread.sender : nil
    }

    /// The sender's name, their address when the message has no name, else "Draft" or
    /// "Unknown sender".
    private var senderName: String {
        thread.shownSender(drafts: inDrafts)
    }
}
