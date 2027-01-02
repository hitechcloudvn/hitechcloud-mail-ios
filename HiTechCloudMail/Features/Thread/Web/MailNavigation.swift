import Foundation

/// Where the mail view may go: nowhere. Only the document HiTechCloud Mail hands it loads; a link the
/// person tapped to the web, to mail, to a phone number or to an email in HiTechCloud Mail is handed to
/// the app (which shows the address or the number first); everything else the mail starts by itself (a meta refresh needs no script, a
/// frame, a form) is cancelled. As the Mac's `webview.rs`.
nonisolated enum MailNavigation: Equatable {
    /// The document HiTechCloud Mail handed the view.
    case load
    /// A tapped link, for the app to open. The view stays where it is.
    case open(URL)
    case cancel

    /// - Parameters:
    ///   - tapped: the person tapped a link (WebKit's `linkActivated`).
    ///   - mainFrame: it would load in the page itself, not in a frame.
    ///   - pendingLoads: documents HiTechCloud Mail handed the view that have not started.
    static func decide(_ url: URL?, tapped: Bool, mainFrame: Bool, pendingLoads: Int) -> MailNavigation {
        guard let url else { return .cancel }
        if !tapped, mainFrame, pendingLoads > 0, url.absoluteString == "about:blank" {
            return .load
        }
        if tapped, isFollowed(url) { return .open(url) }
        return .cancel
    }

    /// The links a person may tap in mail: to the web, to mail, to a phone number, or to
    /// another email of theirs (`hitechcloud-mail:`), which never leaves the app.
    static func isFollowed(_ url: URL) -> Bool {
        leavesApp(url) || AppModel.isMessageLink(url)
    }

    /// Only web, mail and phone links may leave the app, and of those to a phone only a plain
    /// number (`PhoneLink`).
    static func leavesApp(_ url: URL) -> Bool {
        switch url.scheme?.lowercased() {
        case "http", "https": url.host() != nil
        case "mailto": true
        case "tel", "sms": PhoneLink(url) != nil
        default: false
        }
    }
}

nonisolated extension URL {
    /// The host as it is shown before a link opens: a look-alike in other letters in its
    /// `xn--` form, as the address under it, and never percent-encoded. As the Mac's link
    /// pill shows it.
    var shownHost: String { host(percentEncoded: false) ?? "" }
}
