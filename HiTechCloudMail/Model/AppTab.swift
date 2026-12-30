import Foundation

/// The Inbox, or a mailbox: the tabs of a Duo's open screen.
nonisolated enum AppTab: CaseIterable, Identifiable {
    case inbox, mailboxes

    var id: Self { self }

    var title: LocalizedStringResource {
        switch self {
        case .inbox: "Inbox"
        case .mailboxes: "Mailboxes"
        }
    }

    var icon: HiTechCloudMailIcon {
        switch self {
        case .inbox: .inbox
        case .mailboxes: .sidebar
        }
    }
}
