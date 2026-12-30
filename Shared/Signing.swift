import Foundation
import Security

/// What this copy was signed with. People re-sign the unsigned IPA with their own certificate:
/// the App Group and the Keychain group are then their account's, not HiTechCloud's, so both
/// are asked for here instead of written down.
nonisolated enum Signing {
    /// The groups a provisioning profile grants, wildcards (`ABCDE12345.*`) included.
    struct Profile: Equatable, Sendable {
        var appGroups: [String] = []
        var keychainGroups: [String] = []
    }

    /// The app this code runs in. The Notification Service Extension
    /// (HiTechCloudMail.app/PlugIns/NotificationService.appex) must choose as its app does.
    static let app: URL = {
        let url = Bundle.main.bundleURL
        return url.pathExtension == "appex" ? url.deletingLastPathComponent().deletingLastPathComponent() : url
    }()

    /// Nil from the App Store, TestFlight and in the simulator, which carry no profile.
    static let profile = (try? Data(contentsOf: app.appending(path: "embedded.mobileprovision"))).flatMap(profile(in:))

    /// The profile is a plist as it is inside a CMS signature. iOS checked the signature when
    /// it installed the app; this only reads.
    static func profile(in data: Data) -> Profile? {
        guard let start = data.range(of: Data("<?xml".utf8)),
              let end = data.range(of: Data("</plist>".utf8), in: start.upperBound..<data.endIndex),
              let plist = try? PropertyListSerialization.propertyList(from: data.subdata(in: start.lowerBound..<end.upperBound), format: nil),
              let rights = (plist as? [String: Any])?["Entitlements"] as? [String: Any] else { return nil }
        return Profile(
            appGroups: rights["com.apple.security.application-groups"] as? [String] ?? [],
            keychainGroups: rights["keychain-access-groups"] as? [String] ?? []
        )
    }

    /// The App Group to use: the built-in one while it is this app's (or without a profile),
    /// then the first of the profile's that opens.
    static func appGroup(_ builtIn: String, profile: Profile?, opens: (String) -> Bool) -> String {
        guard let profile else { return builtIn }
        return candidates(builtIn, profile.appGroups).first(where: opens) ?? builtIn
    }

    /// The Keychain group to name: chosen as `appGroup` is, but nil when none is this app's.
    /// The Keychain then uses the app's own default group, which every signature has.
    static func keychainGroup(_ builtIn: String?, profile: Profile?, opens: (String) -> Bool) -> String? {
        guard let profile else { return builtIn }
        // Apple's group for smart cards: read only.
        return candidates(builtIn, profile.keychainGroups.filter { $0 != "com.apple.token" }).first(where: opens)
    }

    /// HiTechCloud's first, so an update finds what is already there.
    private static func candidates(_ builtIn: String?, _ granted: [String]) -> [String] {
        [builtIn].compactMap(\.self) + granted.filter { $0 != builtIn && !$0.contains("*") }
    }

    /// Whether the signature lets this process use a Keychain group. Anything but a refusal
    /// counts: before the first unlock the Keychain answers that it is locked.
    static func opensKeychain(_ group: String) -> Bool {
        var query = SharedKeychain.query(service: "vn.hitechcloud.mail.signing", account: "", accessGroup: group)
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        let status = SecItemCopyMatching(query as CFDictionary, nil)
        return status != errSecMissingEntitlement && status != errSecNoAccessForItem
    }
}
