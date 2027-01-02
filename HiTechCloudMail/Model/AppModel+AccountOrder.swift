import Foundation
import HiTechCloudMailCore

/// The accounts' order (06 · Mailboxes · Edit accounts): the order is
/// every list of accounts' (Mailboxes, All inboxes, From), as on the Mac.
extension AppModel {
    // MARK: Order

    /// Moves the accounts at `source` before `destination`, as a list's reorder hands
    /// them over (a place in the list before the move). Shown at once, kept by the engine,
    /// and put back as the engine has it when it refuses (the alert says why). The places
    /// count the accounts turned off, as the engine's do.
    func moveAccounts(from source: IndexSet, to destination: Int) async {
        guard let first = source.first, source.count == 1, allAccounts.indices.contains(first) else { return }
        // The engine takes the place after the move.
        let place = destination > first ? destination - 1 : destination
        guard place != first else { return }
        let id = allAccounts[first].id
        allAccounts.move(fromOffsets: source, toOffset: destination)
        await engine(for: id, report: true) { try $0.moveAccount(accountId: id, to: UInt32(place)) }
        await reloadAccounts()
    }

    // MARK: Settings › Accounts and Spaces

    /// The accounts under their Spaces, in order.
    var arrangement: AccountArrangement {
        AccountArrangement(spaces: spaces.map(\.id), accounts: allAccounts.map { (id: $0.id, space: $0.space) })
    }

    /// Makes what a drag in that list asked for.
    func arrange(_ change: AccountArrangement.Change) async {
        switch change {
        case .space(let id, let place): await moveSpace(id, to: place)
        case .account(let id, let space, let next): await placeAccount(id, in: space, before: next)
        }
    }

    /// Puts an account before another one of a Space, or last in it (nil), and says so with
    /// Undo when that is another Space than its own. The order is every account's, so the
    /// others keep theirs.
    func placeAccount(_ id: Account.ID, in space: String?, before next: Account.ID? = nil) async {
        guard let from = allAccounts.firstIndex(where: { $0.id == id }) else { return }
        let account = allAccounts[from]
        let others = allAccounts.filter { $0.id != id }
        let place: Int = if let next, let index = others.firstIndex(where: { $0.id == next }) {
            index
        } else if let last = others.lastIndex(where: { space == nil || $0.space == space }) {
            last + 1
        } else {
            from
        }
        let target = space ?? account.space
        guard await put(id, at: place, in: target), target != account.space,
              let name = spaces.first(where: { $0.id == target })?.name else { return }
        var toast = Toast(icon: .layers, text: String(localized: "Moved to “\(name)”."), duration: .seconds(6))
        toast.isForSettings = true
        show(toast) { [weak self] in
            // Its Space may have been deleted since.
            guard let self, spaces.contains(where: { $0.id == account.space }) else { return }
            _ = await put(id, at: from, in: account.space)
        }
    }

    /// Whether the engine took both the place, among every account, and the Space.
    private func put(_ id: Account.ID, at place: Int, in space: String) async -> Bool {
        if allAccounts.firstIndex(where: { $0.id == id }) != place {
            guard await engine(for: id, report: true, work: { try $0.moveAccount(accountId: id, to: UInt32(place)) }) != nil else { return false }
        }
        if account(id)?.space != space {
            // It lists the accounts again itself, unless it is refused.
            await setAccountSpace(id, to: space)
            if account(id)?.space == space { return true }
        }
        await reloadAccounts()
        return account(id)?.space == space
    }
}
