import HiTechCloudMailCore

/// The mailbox the phone lists as another account is shown, or its label goes
/// (`PhoneRootView`).
extension AppModel {
    /// The same place once another account or Space shows: its own mailbox of that name, or
    /// the inbox when it has none (a label is one account's).
    func followed(_ list: ListChoice) -> ListChoice {
        let every = showsEveryAccount && spaceAccounts.count > 1
        switch list {
        case .inbox, .templates:
            return list
        case .scheduled:
            guard !isInEmptySpace else { return .inbox }
            return .scheduled(every ? .every : ScheduledList(account: accountID))
        case .listing(let key):
            guard !isInEmptySpace, let accountID else { return .inbox }
            if every {
                return everyAccountMailboxes.contains(key.mailbox) ? .listing(.every(key.mailbox)) : .inbox
            }
            if key.account == accountID { return list }
            if case .label = key.mailbox { return .inbox }
            guard mailboxes(accountID, in: .mailboxes).contains(where: { $0.mailbox == key.mailbox }) else { return .inbox }
            return .listing(ListingKey(account: accountID, mailbox: key.mailbox))
        }
    }

    /// The label shown was deleted.
    func isGone(_ list: ListChoice) -> Bool {
        guard case .listing(let key) = list, case .label(let id) = key.mailbox, mailboxes[key.account]?.isEmpty == false else { return false }
        return !labels(key.account).contains { $0.id == id } && sharedFolder(id, in: key.account) == nil
    }
}
