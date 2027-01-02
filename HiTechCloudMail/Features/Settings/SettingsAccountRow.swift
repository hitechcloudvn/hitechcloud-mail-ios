import SwiftUI

/// The kit's Account Row in Settings: the photo (28), name and address, opening its page.
/// Signed out, it says so, with Sign in again beside it: the card around it is in amber there.
/// The account new messages come from is set in Composing, as on the Mac.
struct SettingsAccountRow: View {
    let account: Account
    var divider = false
    var isSigningIn = false
    /// Signs it in again; nil while it is signed in.
    var signIn: (() -> Void)?
    @Environment(AppModel.self) private var app
    @Environment(\.openSettingsPage) private var open
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        // The largest sizes put Sign in again under the address.
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 0))
        layout {
            Button { open?(.account(account.id)) } label: { row }
                .buttonStyle(.plain)
            if let signIn { signInButton(signIn) }
        }
        .overlay(alignment: .top) {
            if divider { Divider().overlay(Color.borderSubtle) }
        }
    }

    private var row: some View {
        HStack(spacing: 12) {
            AccountAvatar(account: account, size: 28)
            VStack(alignment: .leading, spacing: 0) {
                Text(verbatim: account.name)
                    .hitechcloudmailText(.body)
                    .foregroundStyle(Color.textPrimary)
                // Always there: two accounts signed out can have the same name.
                Text(verbatim: account.email)
                    .hitechcloudmailText(.footnote)
                    .foregroundStyle(Color.textTertiary)
                if signIn != nil {
                    Text("Signed out")
                        .hitechcloudmailText(.footnote)
                        .foregroundStyle(Color.textSecondary)
                }
            }
            .lineLimit(1)
            .frame(maxWidth: .infinity, alignment: .leading)
            if signIn == nil {
                if account.isOff { ListRowValue(Text("Off")) }
            }
        }
        .padding(.leading, 16)
        .padding(.trailing, signIn == nil ? 16 : 8)
        .padding(.vertical, 10)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }

    private func signInButton(_ signIn: @escaping () -> Void) -> some View {
        Button(action: signIn) {
            Text("Sign in again")
                .hitechcloudmailText(.subheadMedium)
                // Dark on amber in both themes, where white would not read.
                .foregroundStyle(Color.black)
                .lineLimit(1)
                .opacity(isSigningIn ? 0 : 1)
                .overlay { if isSigningIn { ProgressView().tint(Color.black) } }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.accentAmber, in: .capsule)
                .frame(minHeight: 44)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .fixedSize()
        .disabled(app.isSigningIn)
        .padding(.leading, dynamicTypeSize.isAccessibilitySize ? 56 : 0)
        .padding(.trailing, 16)
        .accessibilityHint(Text(verbatim: account.email))
    }
}
