import AuthenticationServices
import SwiftUI

/// What signs an account in again from a list of accounts, as the account's own page does: its
/// provider's page, or its password. Its content gets the account being signed in, and the
/// action.
struct AccountSignIn<Content: View>: View {
    @ViewBuilder let content: (Account.ID?, @escaping (Account) -> Void) -> Content
    @Environment(AppModel.self) private var app
    @Environment(\.webAuthenticationSession) private var webAuthenticationSession
    /// The account whose password is asked for.
    @State private var asking: Account?
    /// The account whose provider's page is up.
    @State private var signingIn: Account.ID?

    var body: some View {
        content(signingIn, signIn)
            .sheet(item: $asking) { ReconnectSignInSheet(account: $0) }
    }

    private func signIn(_ account: Account) {
        guard let provider = account.provider else {
            asking = account
            return
        }
        signingIn = account.id
        Task {
            await app.signIn(with: provider, again: account.id, authenticate: webAuthenticationSession.authenticator)
            signingIn = nil
        }
    }
}
