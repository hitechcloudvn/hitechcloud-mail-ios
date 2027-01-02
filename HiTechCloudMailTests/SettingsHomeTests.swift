import HiTechCloudMailCore
import Testing
@testable import HiTechCloudMail

/// Settings' first page: which accounts ask to be signed in to again, and what its rows count.
@MainActor
struct SettingsHomeTests {
    @Test func aSignedOutAccountAsksToBeSignedInToAgain() async {
        let app = Fixture.app(FakeEngine(accounts: [Fixture.gmail, Fixture.imap]))
        await app.start()
        app.signedOut = ["i1"]
        #expect(app.accounts.filter(app.needsSignIn).map(\.id) == ["i1"])

        app.signedOut = []
        #expect(!app.accounts.contains(where: app.needsSignIn))
    }

    @Test func anAccountTurnedOffDoesNotAsk() async throws {
        let app = Fixture.app(FakeEngine(accounts: [Fixture.gmail, Fixture.imap]))
        await app.start()
        app.signedOut = ["i1"]
        var off = try #require(app.accounts.first { $0.id == "i1" })
        off.isOff = true
        #expect(!app.needsSignIn(off))
    }

    @Test func blockedSendersAreCountedOverEveryAccount() async {
        let app = Fixture.app(FakeEngine(accounts: [Fixture.gmail, Fixture.imap]))
        await app.start()
        #expect(app.blockedCount == 0)
        app.blockedSenders = [
            "g1": ["ana@example.com"],
            "i1": ["deals@example.com", "spam@example.com"],
            // One that was removed since is not counted.
            "gone": ["old@example.com"],
        ]
        #expect(app.blockedCount == 3)
    }
}
