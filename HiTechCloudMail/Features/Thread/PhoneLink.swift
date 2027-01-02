import Foundation

/// A phone number a mail links to (`tel:` or `sms:`), checked before it is shown. What it
/// opens is made again from the number alone, so it calls what the person was shown and
/// nothing more: a text's words and an extension written beside the number are left out.
nonisolated struct PhoneLink: Equatable {
    enum Action {
        case call, message
    }

    let action: Action
    /// As the link writes it, percent-decoded, with the spaces and dashes it has.
    let number: String
    let url: URL

    /// `nil` for anything but a plain number: a code with `*` or `#` can change the phone's
    /// settings (call forwarding), and letters or invisible characters can hide what is called.
    init?(_ link: URL) {
        let scheme: String
        switch link.scheme?.lowercased() {
        case "tel": (action, scheme) = (.call, "tel")
        case "sms": (action, scheme) = (.message, "sms")
        default: return nil
        }
        var written = link.absoluteString.dropFirst(scheme.count + 1)
        if written.hasPrefix("//") { written = written.dropFirst(2) }
        // What follows is not the number: `;ext=`, `?body=`, and `&body=` as older links have it.
        written = written.prefix { !";?&".contains($0) }
        guard let decoded = written.removingPercentEncoding else { return nil }

        number = decoded.trimmingCharacters(in: .whitespaces)
        var dialled = ""
        for character in number {
            switch character {
            case "0", "1", "2", "3", "4", "5", "6", "7", "8", "9": dialled.append(character)
            case "+" where dialled.isEmpty: dialled.append(character)
            // A pause before a conference's code. In a text it would be a second person.
            case "," where action == .call && !dialled.isEmpty: dialled.append(character)
            case " ", "\u{A0}", "-", ".", "(", ")", "/": continue
            default: return nil
            }
        }
        // Longer than any number with its code: it would not be shown whole.
        guard dialled.filter(\.isNumber).count >= 3, number.count <= 40,
              let url = URL(string: "\(scheme):\(dialled)") else { return nil }
        self.url = url
    }
}
