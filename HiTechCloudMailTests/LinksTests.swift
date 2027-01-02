import Foundation
import HiTechCloudMailCore
import Testing
@testable import HiTechCloudMail

/// Links to an email (`hitechcloud-mail://message/…`): opened, never acted on, and copied.
@MainActor
struct LinksTests {
    private let link = URL(string: "hitechcloud-mail://message/a@x.test")!
    private let second = HiTechCloudMailCore.Account(id: "g2", email: "ana@example.com", kind: .gmail, isDefault: false, aliases: [])

    @Test func aLinkOpensItsConversationAndChangesNothing() async throws {
        let engine = FakeEngine(accounts: [Fixture.gmail, second])
        engine.state.withLock { state in
            state.linked["<a@x.test>"] = LinkedMessage(accountId: "g2", threadId: "t9")
            state.remote["g2"] = ["t9": Fixture.row("t9")]
        }
        let app = Fixture.app(engine)
        // The tap that starts the app waits for it to be open.
        app.openMessageLink(link)
        #expect(app.openingLink == nil)
        #expect(engine.calls.isEmpty)
        app.isSearching = true
        await app.start()
        await app.openingLink?.value
        let id = MailThread.ID(account: "g2", thread: "t9")
        #expect(app.notifiedThread?.id == id)
        #expect(app.thread(id)?.subject == "Subject t9")
        #expect(app.toast == nil)
        #expect(app.alert == nil)
        #expect(!app.isSearching)
        #expect(app.waitingLink == nil)
        let changes = ["apply", "relabel", "move", "snooze", "send", "queue", "save"]
        #expect(!engine.calls.contains { call in changes.contains { call.hasPrefix($0) } })
    }

    @Test func aMailtoLinkThatStartsTheAppWaitsForItToBeOpen() async throws {
        let app = Fixture.app(FakeEngine(accounts: [Fixture.gmail]))
        app.openLink(try #require(URL(string: "mailto:ben@example.com?subject=Lunch")))
        #expect(app.composer == nil)
        app.isSearching = true
        await app.start()
        let composer = try #require(app.composer)
        #expect(composer.to == ["ben@example.com"])
        #expect(composer.subject == "Lunch")
        #expect(!app.isSearching)
        #expect(app.waitingLink == nil)
    }

    @Test func aLinkNoAccountHasSaysSo() async {
        let app = Fixture.app(FakeEngine(accounts: [Fixture.gmail]))
        await app.start()
        app.openMessageLink(link)
        await app.openingLink?.value
        #expect(app.toast?.text == String(localized: "HiTechCloud Mail couldn’t find that email in your accounts."))
        #expect(app.notifiedThread == nil)
    }

    @Test func aNewerVersionsLinkIsNotLookedFor() async throws {
        let engine = FakeEngine(accounts: [Fixture.gmail])
        let app = Fixture.app(engine)
        await app.start()
        app.openMessageLink(try #require(URL(string: "hitechcloud-mail://archive/a@x.test")))
        await app.openingLink?.value
        #expect(app.toast?.text == String(localized: "HiTechCloud Mail can’t open that link."))
        #expect(!engine.calls.contains { $0.hasPrefix("findLinked") })
    }

    @Test func offlineIsNotTheSameAsNotFound() async {
        let engine = FakeEngine(accounts: [Fixture.gmail])
        let app = Fixture.app(engine)
        await app.start()
        engine.fail("findLinkedMessage", with: .Offline)
        app.openMessageLink(link)
        await app.openingLink?.value
        #expect(app.alert == .offline)
        #expect(app.toast == nil)
        // No account could be asked, and the engine says only that none has it.
        app.alert = nil
        app.isOffline = false
        app.hasNetwork = false
        app.openMessageLink(link)
        await app.openingLink?.value
        #expect(app.alert == .offline)
        #expect(app.toast == nil)
    }

    @Test func aSecondLinkTakesOver() async throws {
        let engine = FakeEngine(accounts: [Fixture.gmail])
        engine.state.withLock { state in
            state.linked["<a@x.test>"] = LinkedMessage(accountId: "g1", threadId: "t1")
            state.linked["<b@x.test>"] = LinkedMessage(accountId: "g1", threadId: "t2")
            state.remote["g1"] = ["t1": Fixture.row("t1"), "t2": Fixture.row("t2")]
        }
        let app = Fixture.app(engine)
        await app.start()
        app.openMessageLink(link)
        let first = app.openingLink
        app.openMessageLink(try #require(URL(string: "hitechcloud-mail://message/b@x.test")))
        await first?.value
        await app.openingLink?.value
        #expect(app.notifiedThread?.id.thread == "t2")
    }

    @Test func onlyHiTechCloudMailsOwnSchemeIsItsLink() throws {
        for own in ["hitechcloud-mail://message/a", "HITECHCLOUD-MAIL:anything"] {
            #expect(AppModel.isMessageLink(try #require(URL(string: own))), "\(own)")
        }
        for other in ["https://hitechcloud.vn", "hitechcloudmail", "hitechcloud-mail-sig:a", "hitechcloud-mail-image:https://x", "mailto:hitechcloud-mail:a"] {
            #expect(!AppModel.isMessageLink(try #require(URL(string: other))), "\(other)")
        }
    }

    @Test func theLinkCopiedIsTheLatestMessagesThatHasOne() async {
        let engine = FakeEngine(accounts: [Fixture.gmail])
        engine.state.withLock { state in
            let messages = ["<one@x.test>", "<two@x.test>", ""].map(Self.message)
            state.threads["t1"] = HiTechCloudMailCore.MailThread(id: "t1", messages: messages)
        }
        let app = Fixture.app(engine)
        await app.start()
        let link = await app.messageLink(to: MailThread.ID(account: "g1", thread: "t1"))
        #expect(link == "hitechcloud-mail://message/%3Ctwo@x.test%3E")
    }

    private static func message(_ messageID: String) -> MailMessage {
        MailMessage(
            key: "", from: HiTechCloudMailCore.Person(name: "Ana Lima", address: "ana@example.com"), to: [], cc: [], bcc: [], replyTo: nil,
            sender: "Ana Lima", address: "ana@example.com", others: [], messageId: messageID,
            timestampMs: 1_800_000_000_000, snippet: "", blocks: [], text: "Hi", html: nil,
            attachments: [], unsubscribe: nil, authenticity: .unknown, ownCopy: false
        )
    }
}
