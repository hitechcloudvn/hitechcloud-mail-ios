import Foundation
import HiTechCloudMailCore
import Testing
@testable import HiTechCloudMail

/// Settings › Accounts and Spaces: what dragging a row changes, and that the engine keeps it.
@MainActor
struct AccountArrangementTests {
    /// home: a, b · work: c, d · side: none.
    private let three = AccountArrangement(
        spaces: ["home", "work", "side"],
        accounts: [(id: "a", space: "home"), (id: "c", space: "work"), (id: "b", space: "home"), (id: "d", space: "work")]
    )

    @Test func accountsAreUnderTheirSpaceInOrder() {
        #expect(three.rows == [
            .space("home"), .account("a"), .account("b"), .space("work"), .account("c"), .account("d"), .space("side"), .empty("side"),
        ])
    }

    @Test func anAccountMovesInItsOwnSpace() {
        #expect(three.change(from: 1, to: 3) == .account("a", space: "home", before: nil))
        #expect(three.change(from: 2, to: 1) == .account("b", space: "home", before: "a"))
    }

    @Test func anAccountMovesToAnotherSpace() {
        #expect(three.change(from: 1, to: 5) == .account("a", space: "work", before: "d"))
        // Under a Space's name or its "No accounts" row, it is the only one there.
        #expect(three.change(from: 1, to: 7) == .account("a", space: "side", before: nil))
        #expect(three.change(from: 1, to: 8) == .account("a", space: "side", before: nil))
        // Above the first Space: first in it.
        #expect(three.change(from: 4, to: 0) == .account("c", space: "home", before: "a"))
    }

    @Test func aSpaceTakesItsAccountsAlong() throws {
        let change = try #require(three.change(from: 3, to: 0))
        #expect(change == .space("work", to: 0))
        #expect(Array(three.applying(change).prefix(4)) == [.space("work"), .account("c"), .account("d"), .space("home")])
        #expect(three.change(from: 0, to: 8) == .space("home", to: 2))
    }

    @Test func aDragThatEndsWhereItStartedChangesNothing() {
        #expect(three.change(from: 1, to: 1) == nil)
        #expect(three.change(from: 1, to: 2) == nil)
        // A Space dropped among its own accounts, and the first account over its Space's name.
        #expect(three.change(from: 0, to: 2) == nil)
        #expect(three.change(from: 1, to: 0) == nil)
    }

    @Test func theRowsShownMeanwhileAreTheOnesKept() throws {
        let change = try #require(three.change(from: 1, to: 8))
        #expect(three.applying(change) == [
            .space("home"), .account("b"), .space("work"), .account("c"), .account("d"), .space("side"), .account("a"),
        ])
        let alone = AccountArrangement(spaces: ["home", "work"], accounts: [(id: "a", space: "home")])
        #expect(alone.applying(.account("a", space: "work", before: nil)) == [.space("home"), .empty("home"), .space("work"), .account("a")])
    }

    @Test func withoutSpacesOnlyTheOrderChanges() throws {
        let flat = AccountArrangement(spaces: [], accounts: [(id: "a", space: ""), (id: "b", space: ""), (id: "c", space: "")])
        let change = try #require(flat.change(from: 0, to: 2))
        #expect(change == .account("a", space: nil, before: "c"))
        #expect(flat.applying(change) == [.account("b"), .account("a"), .account("c")])
        #expect(flat.change(from: 0, to: 3) == .account("a", space: nil, before: nil))
    }

    // MARK: Kept by the engine

    /// Gmail and IMAP in Personal, Microsoft in Work.
    private func spaced() async throws -> (app: AppModel, engine: FakeEngine, personal: String, work: String) {
        let engine = FakeEngine(accounts: [Fixture.gmail, Fixture.imap, Fixture.microsoft])
        let app = Fixture.app(engine)
        await app.start()
        let work = try #require(await app.addSpace(name: "Work", icon: nil, color: nil, moving: ["o1"], shows: false))
        let personal = try #require(app.spaces.first { $0.id != work }?.id)
        return (app, engine, personal, work)
    }

    @Test func anOrderInsideASpaceIsKept() async throws {
        let (app, engine, personal, _) = try await spaced()
        await app.arrange(.account("i1", space: personal, before: "g1"))
        #expect(app.allAccounts.map(\.id) == ["i1", "g1", "o1"])
        #expect(engine.calls.contains("moveAccount i1 0"))
        // It stayed in its Space: nothing to say.
        #expect(app.toast == nil)
    }

    @Test func movingToAnotherSpaceIsSaidAndUndone() async throws {
        let (app, _, personal, work) = try await spaced()
        app.showsSettings = true
        await app.arrange(.account("g1", space: work, before: nil))
        #expect(app.account("g1")?.space == work)
        #expect(app.allAccounts.map(\.id) == ["i1", "o1", "g1"])
        let undo = try #require(app.settingsToast?.action)

        await app.run(undo)
        #expect(app.account("g1")?.space == personal)
        #expect(app.allAccounts.map(\.id) == ["g1", "i1", "o1"])
    }

    @Test func aRefusedMoveIsPutBack() async throws {
        let (app, engine, personal, work) = try await spaced()
        engine.fail("setAccountSpace", with: .Invalid(message: "No."))
        await app.placeAccount("g1", in: work)
        #expect(app.account("g1")?.space == personal)
        #expect(app.toast == nil)
        #expect(app.alert != nil)
    }
}
