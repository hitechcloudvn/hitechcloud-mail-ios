import SwiftUI

/// The first line of a row in a list of several accounts: whose mail it is, its colour and
/// name, with the time across from it. Who wrote and the subject below keep the whole width.
struct RowAccountLine: View {
    let account: Account
    let time: String
    /// The time in heavier type and the accent, as an unread thread's row has it.
    var isUnread = false
    @Environment(AppModel.self) private var app

    var body: some View {
        HStack(spacing: 6) {
            AccountStripeDot(id: account.id)
            Text(verbatim: app.distinctName(account))
                .hitechcloudmailText(.footnote)
                .foregroundStyle(Color.textSecondary)
                .lineLimit(1)
            Spacer(minLength: 8)
            Text(verbatim: time)
                .hitechcloudmailText(isUnread ? .footnoteSemibold : .footnote)
                .foregroundStyle(isUnread ? Color.accent : Color.textTertiary)
                .fixedSize()
        }
        // Read out after who wrote and what.
        .accessibilitySortPriority(-1)
    }
}

/// The colour that tells an account from the others (`AppModel.accountStripe`), as a dot
/// beside its name; nothing with one account.
struct AccountStripeDot: View {
    let id: Account.ID
    @Environment(AppModel.self) private var app

    static let size: CGFloat = 7

    var body: some View {
        if let tint = Color(engineHex: app.accountStripe(id)) {
            Circle()
                .fill(tint)
                .frame(width: Self.size, height: Self.size)
                .accessibilityHidden(true)
        }
    }
}
