import Foundation
@testable import HiTechCloudMail
import Testing

struct PhoneLinkTests {
    private func phone(_ link: String) throws -> PhoneLink? {
        PhoneLink(try #require(URL(string: link), "\(link)"))
    }

    @Test(arguments: [
        ("tel:+33123456789", "+33123456789", "tel:+33123456789"),
        ("TEL:+33%201%2023%2045%2067%2089", "+33 1 23 45 67 89", "tel:+33123456789"),
        ("tel:%2B1-(201)-555.0123", "+1-(201)-555.0123", "tel:+12015550123"),
        ("tel://0123456789", "0123456789", "tel:0123456789"),
        ("tel:%200123456789%20", "0123456789", "tel:0123456789"),
        ("tel:+1-201-555-0123;ext=12", "+1-201-555-0123", "tel:+12015550123"),
        ("tel:+12015550123,,4567", "+12015550123,,4567", "tel:+12015550123,,4567"),
        ("tel:112", "112", "tel:112"),
    ])
    func aNumberIsShownDecodedAndCalledAsShown(link: String, number: String, opens: String) throws {
        let phone = try #require(try phone(link))
        #expect(phone.action == .call)
        #expect(phone.number == number)
        #expect(phone.url.absoluteString == opens)
    }

    @Test(arguments: ["sms:+33612345678", "sms:+33612345678?body=YES", "sms:+33612345678&body=YES", "sms://+33612345678"])
    func aTextGoesToTheNumberWithoutTheMailsWords(link: String) throws {
        let phone = try #require(try phone(link))
        #expect(phone.action == .message)
        #expect(phone.number == "+33612345678")
        #expect(phone.url.absoluteString == "sms:+33612345678")
    }

    @Test(arguments: [
        // Codes that act on the phone, plain, encoded or after a number.
        "tel:*21*0123456789%23", "tel:%2A21%2A0123456789%23", "tel:*%2306%23", "tel:0123456789#", "tel:**21*0123456789%23",
        "tel:0123456789,%2321", "sms:*100%23",
        // Encoded twice, letters, other digits, a direction mark, a plus in the middle.
        "tel:%252A21", "tel:1-800-FLOWERS", "tel:%D9%A1%D9%A2%D9%A3%D9%A4", "tel:0123%E2%80%AE456789", "tel:012+3456",
        // Two people, nobody, and too long to show.
        "sms:+33612345678,+33612345679", "tel:", "tel:12", "tel:,,,", "tel:+3312345678901234567890123456789012345678901",
        "https://example.com/0123456789", "telprompt:0123456789", "facetime:0123456789",
    ])
    func anythingButAPlainNumberIsRefused(link: String) throws {
        #expect(try phone(link) == nil)
    }
}
