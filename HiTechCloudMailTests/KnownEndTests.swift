import Foundation
import HiTechCloudMailCore
import Testing
@testable import HiTechCloudMail

/// How far a list was read, after a mail check: its end stays known, and its next page is the
/// one after what is listed.
@MainActor
struct KnownEndTests {
    private static let sent = ListingKey(account: "i1", mailbox: .sent)

    /// "a" to "d" of Sent in two pages, `end`: the second is the last. Then checked, with
    /// `kept` on the device and `next` after it.
    private func checkedAgain(kept: [String], next: String?, end: Bool) async -> Listing? {
        let engine = FakeEngine(accounts: [Fixture.imap])
        func rows(_ ids: [String]) -> [HiTechCloudMailCore.ThreadRow] {
            ids.enumerated().map { Fixture.row($1, at: Int64(100 - $0)) }
        }
        engine.state.withLock { state in
            state.fresh[Self.sent] = ThreadPage(threads: rows(["a", "b"]), nextPage: "p2")
            state.more[Self.sent] = ThreadPage(threads: rows(["c", "d"]), nextPage: end ? nil : "p3")
        }
        let app = Fixture.app(engine)
        await app.start()
        await app.show(Self.sent)
        await app.loadMore(Self.sent)
        #expect(app.listings[Self.sent]?.threads.count == 4)
        engine.state.withLock { $0.fresh[Self.sent] = ThreadPage(threads: rows(kept), nextPage: next) }
        await app.refresh(Self.sent)
        #expect(app.listings[Self.sent]?.threads.map(\.id.thread) == kept)
        return app.listings[Self.sent]
    }

    /// Blocked mail is not listed, so the engine finds a page after fewer rows than the
    /// server has.
    @Test func theEndStaysKnownWhileEveryRowIsListed() async {
        #expect(await checkedAgain(kept: ["new", "a", "b", "c", "d"], next: "p2", end: true)?.nextPage == nil)
    }

    @Test func aPlaceFurtherDownStaysWhileEveryRowIsListed() async {
        #expect(await checkedAgain(kept: ["new", "a", "b", "c", "d"], next: "p2", end: false)?.nextPage == "p3")
    }

    @Test(arguments: [true, false]) func aListThatLostItsOlderRowsGoesOnAfterTheFirstPage(end: Bool) async {
        #expect(await checkedAgain(kept: ["new", "a"], next: "p2", end: end)?.nextPage == "p2")
    }

    @Test func olderMailThatCameInMayHaveMoreAfterIt() async {
        #expect(await checkedAgain(kept: ["a", "b", "c", "d", "older"], next: "p2", end: true)?.nextPage == "p2")
    }

    // MARK: All inboxes

    private static let inbox = ListingKey(account: "i1", mailbox: .inbox)

    /// All inboxes read to its end, 45 conversations of one account, then that account's inbox
    /// checked by itself: the device keeps `kept` of them for it, with more after.
    private func allInboxes(kept: (([HiTechCloudMailCore.ThreadRow]) -> [HiTechCloudMailCore.ThreadRow])) async -> (AppModel, [String]) {
        let engine = FakeEngine(accounts: [Fixture.gmail, Fixture.imap])
        let rows = (1...45).map { index in
            var row = Fixture.row("r\(index)", at: 1_800_000_000 - Int64(index))
            row.accountId = "i1"
            return row
        }
        engine.state.withLock { $0.allInboxes = Array(rows.prefix(30)) }
        let app = Fixture.app(engine)
        await app.start()
        await app.showAllInboxes()
        #expect(app.allInboxesListing?.nextPage != nil)
        engine.state.withLock { $0.allInboxes = rows }
        await app.loadMoreAllInboxes()
        #expect(app.allInboxesListing?.nextPage == nil)
        engine.state.withLock { $0.fresh[Self.inbox] = ThreadPage(threads: kept(rows), nextPage: "p2") }
        await app.refresh(Self.inbox)
        return (app, rows.map(\.id))
    }

    @Test func anAccountsCheckLeavesTheEndOfAllInboxesKnown() async {
        let (app, ids) = await allInboxes { Array($0.prefix(30)) }
        #expect(app.allInboxesListing?.threads.map(\.id.thread) == ids)
        #expect(app.allInboxesListing?.nextPage == nil)
        await app.refreshAllInboxes()
        #expect(app.allInboxesListing?.nextPage == nil)
    }

    @Test func allInboxesHasMoreWhenTheAccountsNewMailDoesNotMeetTheRest() async {
        let (app, _) = await allInboxes { _ in
            (0..<30).map { Fixture.row("new\($0)", at: 1_900_000_000 - Int64($0)) }
        }
        #expect(app.allInboxesListing?.nextPage != nil)
    }
}
