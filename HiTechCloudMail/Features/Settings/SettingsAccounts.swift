import SwiftUI

/// The accounts on Settings' first page: one row to all of them and their Spaces, however many
/// there are, then the ones signed out, to sign in again from here.
struct SettingsAccounts: View {
    @Environment(AppModel.self) private var app

    /// The pictures the row shows.
    private static let firstFew = 3

    var body: some View {
        AccountSignIn { signingIn, signIn in
            GroupCard {
                NavigationLink(value: SettingsRoute.accounts) { row }
                    .buttonStyle(.plain)
                ForEach(app.allAccounts.filter(app.needsSignIn)) { account in
                    SettingsAccountRow(account: account, divider: true, isSigningIn: signingIn == account.id) { signIn(account) }
                        .background(Color.accentAmber.opacity(0.14))
                }
            }
            .animation(.smooth, value: app.signedOut)
        }
    }

    private var row: some View {
        HStack(spacing: 12) {
            pictures
            VStack(alignment: .leading, spacing: 0) {
                AccountsSettingsView.title(accounts: app.allAccounts.count, hasSpaces: app.hasSpaces)
                    .hitechcloudmailText(.body)
                    .foregroundStyle(Color.textPrimary)
                Text(verbatim: summary)
                    .hitechcloudmailText(.footnote)
                    .foregroundStyle(Color.textTertiary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            ListRowChevron()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }

    /// The first accounts' pictures, each over the next.
    private var pictures: some View {
        HStack(spacing: -10) {
            ForEach(Array(app.allAccounts.prefix(Self.firstFew).enumerated()), id: \.element.id) { index, account in
                AccountAvatar(account: account, size: 28)
                    .padding(2)
                    .background(Color.surfaceRaised, in: .circle)
                    .zIndex(Double(-index))
            }
        }
        .padding(-2)
        .accessibilityHidden(true)
    }

    /// The address of the only account, or how many there are, and how many Spaces.
    private var summary: String {
        let accounts = app.allAccounts
        if accounts.count == 1, !app.hasSpaces { return accounts[0].email }
        let count = String(localized: "\(accounts.count) accounts", comment: "Settings › Spaces: how many accounts a Space has.")
        guard app.hasSpaces else { return count }
        return count + " · " + String(localized: "\(app.spaces.count) Spaces", comment: "Settings: under Accounts and Spaces, how many Spaces there are.")
    }
}
