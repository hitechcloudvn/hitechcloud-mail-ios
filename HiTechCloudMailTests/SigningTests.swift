import Foundation
import Testing
@testable import HiTechCloudMail

/// Which App Group and Keychain group a copy uses, by the provisioning profile it was signed with.
struct SigningTests {
    private let group = "group.vn.hitechcloud.mail"
    private let keychain = "ABCDE12345.vn.hitechcloud.mail"

    /// A profile as Apple gives it: a plist among the bytes of its CMS signature.
    private func file(_ rights: String) -> Data {
        let xml = """
        <?xml version="1.0" encoding="UTF-8"?>
        <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
        <plist version="1.0"><dict><key>Name</key><string>Test</string><key>Entitlements</key><dict>\(rights)</dict></dict></plist>
        """
        return Data([0x30, 0x82, 0xFF, 0x00, 0x80, 0xFE]) + Data(xml.utf8) + Data([0xA0, 0x82, 0x00, 0xFF])
    }

    @Test func readsTheGroupsOfAProfile() {
        let rights = """
        <key>com.apple.security.application-groups</key><array><string>group.other</string></array>
        <key>keychain-access-groups</key><array><string>ZZZZZ99999.*</string><string>com.apple.token</string></array>
        """
        #expect(Signing.profile(in: file(rights)) == Signing.Profile(appGroups: ["group.other"], keychainGroups: ["ZZZZZ99999.*", "com.apple.token"]))
        #expect(Signing.profile(in: file("<key>get-task-allow</key><true/>")) == Signing.Profile())
        #expect(Signing.profile(in: Data("<?xml".utf8)) == nil)
        #expect(Signing.profile(in: Data([1, 2, 3])) == nil)
    }

    @Test func withoutAProfileTheBuiltInGroupsStay() {
        // The App Store and TestFlight: nothing is even asked.
        #expect(Signing.appGroup(group, profile: nil) { _ in false } == group)
        #expect(Signing.keychainGroup(keychain, profile: nil) { _ in false } == keychain)
        #expect(Signing.keychainGroup(nil, profile: nil) { _ in true } == nil)
    }

    @Test func hiTechCloudsOwnProfileKeepsTheBuiltInGroups() {
        let own = Signing.Profile(appGroups: ["group.a", group], keychainGroups: ["ABCDE12345.*"])
        #expect(Signing.appGroup(group, profile: own) { _ in true } == group)
        #expect(Signing.keychainGroup(keychain, profile: own) { $0 == keychain } == keychain)
    }

    @Test func aReSignedCopyUsesTheSignersGroups() {
        let theirs = Signing.Profile(appGroups: ["group.*", "group.other"], keychainGroups: ["ZZZZZ99999.*", "com.apple.token", "ZZZZZ99999.other"])
        #expect(Signing.appGroup(group, profile: theirs) { $0 != group } == "group.other")
        // Unsigned builds carry no team in the built-in group.
        #expect(Signing.keychainGroup("vn.hitechcloud.mail", profile: theirs) { $0 != "vn.hitechcloud.mail" } == "ZZZZZ99999.other")
    }

    @Test func aProfileWithoutGroupsLeavesTheKeychainsDefault() {
        let bare = Signing.Profile(keychainGroups: ["ZZZZZ99999.*"])
        #expect(Signing.keychainGroup("vn.hitechcloud.mail", profile: bare) { $0 != "vn.hitechcloud.mail" } == nil)
        #expect(Signing.appGroup(group, profile: bare) { _ in false } == group)
    }

    /// The question asked of the real Keychain, which the simulator answers as an iPhone does.
    @Test func theKeychainRefusesAGroupThatIsNotTheApps() {
        #expect(!Signing.opensKeychain("ZZZZZ99999.not.this.app"))
        if let own = SharedKeychain.accessGroup { #expect(Signing.opensKeychain(own)) }
    }
}
