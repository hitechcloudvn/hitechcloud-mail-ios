import Foundation

/// The App Group the app and its Notification Service Extension share
/// (`com.apple.security.application-groups` in both targets' entitlements). It holds no
/// mail: the notification ledger (account and thread ids with a time), the lock the
/// extension takes while it reads new mail, and the engine's store of senders' pictures
/// (encrypted, its key in the shared Keychain), which the extension reads for a push's
/// notification (`PushPictures`). A copy re-signed by someone else uses a group of theirs.
nonisolated enum AppGroup {
    private static let builtIn = "group.vn.hitechcloud.mail"
    static let id = Signing.appGroup(builtIn, profile: Signing.profile) {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: $0) != nil
    }

    /// The group's defaults; the process's own when the group is not there (a build
    /// without the entitlement), so nothing crashes.
    static var defaults: UserDefaults {
        UserDefaults(suiteName: id) ?? .standard
    }

    /// The group's folder, nil without the entitlement.
    static var container: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: id)
    }

    /// Where the engine keeps the stores no account owns (senders' pictures, brand logos):
    /// the app makes it (`EngineFolders.prepareShared`), the extension only reads it. Someone
    /// else's group can hold other apps too, a second copy of this one included: the folder
    /// then carries the app's bundle id.
    static var engineFolder: URL? {
        let owner = id == builtIn ? "" : " \(Bundle(url: Signing.app)?.bundleIdentifier ?? "")"
        return container?.appending(path: "HiTechCloud Mail\(owner)", directoryHint: .isDirectory)
    }
}
