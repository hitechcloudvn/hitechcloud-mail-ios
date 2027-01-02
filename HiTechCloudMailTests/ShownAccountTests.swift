import Foundation
import HiTechCloudMailCore
import Testing
@testable import HiTechCloudMail

/// The iPhone's one choice of an account, in the drawer or the account menu: the Inbox and the
/// mailboxes listed follow it.
@MainActor
struct ShownAccountTests {
    private func app(_ accounts: [HiTechCloudMailCore.Account] = [Fixture.gmail, Fixture.imap]) async -> AppModel {
        let app = Fixture.app(FakeEngine(accounts: accounts))
        // The iPhone's layout.
        app.inboxFollowsMailboxes = true
        await app.start()
        return app
    }

    @Test func theInboxAndMailboxesShowTheSameAccount() async {
        let app = await app()
        #expect(app.showsEveryAccount)
        #expect(app.inboxKey == .allInboxes)

        app.showAccount("i1")
        #expect(!app.showsEveryAccount)
        #expect(app.accountID == "i1")
        #expect(app.inboxKey == ListingKey(account: "i1", mailbox: .inbox))

        app.showAccount(nil)
        #expect(app.showsEveryAccount)
        #expect(app.inboxKey == .allInboxes)
    }

    /// The mailbox listed goes with the account: its own of that name, or the inbox when it has none.
    @Test func theMailboxListedFollowsTheAccount() async {
        let app = await app()
        app.showAccount("g1")
        #expect(app.followed(.listing(.every(.starred))) == .listing(ListingKey(account: "g1", mailbox: .starred)))
        // An account without it, and a label of another account: the inbox.
        #expect(app.followed(.listing(.every(.allMail))) == .inbox)
        #expect(app.followed(.listing(ListingKey(account: "i1", mailbox: .label(id: "x")))) == .inbox)
        let own = ListChoice.listing(ListingKey(account: "g1", mailbox: .label(id: "L1")))
        #expect(app.followed(own) == own)
        app.showAccount(nil)
        #expect(app.followed(.listing(ListingKey(account: "g1", mailbox: .sent))) == .listing(.every(.sent)))
        #expect(app.followed(own) == .inbox)
        #expect(app.followed(.scheduled(ScheduledList(account: "g1"))) == .scheduled(.every))
        #expect(app.followed(.templates) == .templates)
    }

    @Test func aDeletedLabelIsGone() async throws {
        let app = await app()
        let label = try #require(app.labels("g1").first)
        #expect(!app.isGone(.listing(ListingKey(account: "g1", mailbox: .label(id: label.id)))))
        #expect(app.isGone(.listing(ListingKey(account: "g1", mailbox: .label(id: "nowhere")))))
        #expect(!app.isGone(.inbox))
    }

    @Test func oneAccountHasNothingToGoBetween() async {
        let app = await app([Fixture.gmail])
        app.showAccount(nil)
        #expect(!app.showsEveryAccount)
        #expect(app.accountID == "g1")
        #expect(app.inboxKey == ListingKey(account: "g1", mailbox: .inbox))
    }

    @Test func anAccountPickedLeavesTheListToSignInTo() async {
        let app = await app()
        for stop in ["i1", "i1", nil] {
            app.signedOut = ["g1"]
            app.reconnecting = ["g1", "i1"]
            app.showAccount(stop)
            #expect(app.reconnecting.isEmpty)
        }
    }

    @Test func theOneAccountLeftShowsItsOwnMailboxes() async {
        let app = await app()
        #expect(app.showsEveryAccount)
        await app.removeAccount("i1")
        #expect(app.accountID == "g1")
        #expect(!app.showsEveryAccount)
    }

    @Test func theAccountPickedStaysAsTheLayoutChanges() async {
        let app = await app()
        app.inboxMergesAccounts = true
        app.showAccount("i1")
        app.inboxFollowsMailboxes = false
        #expect(!app.isInboxMerged)
        #expect(app.inboxKey == ListingKey(account: "i1", mailbox: .inbox))
    }

    @Test func eachSpaceComesBackOnItsAccount() async throws {
        let app = await app([Fixture.gmail, Fixture.imap, Fixture.microsoft])
        await app.addSpace(name: "Work", icon: "briefcase", color: nil, moving: ["o1"], shows: false)
        let personal = app.activeSpace
        let work = try #require(app.spaces.first { $0.name == "Work" }?.id)
        app.showAccount("i1")
        await app.switchSpace(work)
        #expect(app.accountID == "o1")
        // Another Space's account is not one to show.
        app.showAccount("g1")
        #expect(app.accountID == "o1")
        await app.switchSpace(personal)
        #expect(app.accountID == "i1")
        #expect(app.inboxKey == ListingKey(account: "i1", mailbox: .inbox))
    }

    @Test func theLaunchShowsEveryAccountAsTheInboxDid() async {
        let app = Fixture.app(FakeEngine(accounts: [Fixture.gmail, Fixture.imap]))
        let store = PlaceStore(defaults: UserDefaults(suiteName: "tests.\(UUID().uuidString)")!)
        store.place = PlaceStore.Place(account: "i1", split: nil, allInboxes: false)
        app.placeStore = store
        app.inboxFollowsMailboxes = true
        await app.start()
        #expect(app.showsEveryAccount)
        #expect(app.isInboxMerged)
    }
}
