import Foundation

/// The accounts under their Spaces, in order, as Settings › Accounts and Spaces lists them in
/// one list, and what dragging one of its rows changes. Without Spaces, the accounts alone.
nonisolated struct AccountArrangement: Equatable, Sendable {
    nonisolated enum Row: Hashable, Identifiable, Sendable {
        case space(String)
        case account(Account.ID)
        /// Under a Space with no account: an account can be dropped there.
        case empty(String)

        var id: String {
            switch self {
            case .space(let id): "space:" + id
            case .account(let id): "account:" + id
            case .empty(let id): "empty:" + id
            }
        }
    }

    /// What a drag asks of the engine.
    nonisolated enum Change: Equatable, Sendable {
        case space(String, to: Int)
        /// Into a Space (nil without Spaces), before one of its accounts or last (nil).
        case account(Account.ID, space: String?, before: Account.ID?)
    }

    let rows: [Row]

    init(spaces: [String], accounts: [(id: Account.ID, space: String)]) {
        guard !spaces.isEmpty else {
            rows = accounts.map { .account($0.id) }
            return
        }
        rows = spaces.flatMap { space -> [Row] in
            let members = accounts.filter { $0.space == space }.map { Row.account($0.id) }
            return [.space(space)] + (members.isEmpty ? [.empty(space)] : members)
        }
    }

    /// The change a drag from `source` to `destination` makes, both as a list's reorder hands
    /// them over (places before the move). Nil when it changes nothing.
    func change(from source: Int, to destination: Int) -> Change? {
        guard rows.indices.contains(source) else { return nil }
        var moved = rows
        moved.move(fromOffsets: IndexSet(integer: source), toOffset: destination)
        let at = destination > source ? destination - 1 : destination
        guard at != source, moved.indices.contains(at) else { return nil }
        switch rows[source] {
        case .space(let id):
            // Its place among the Spaces: its accounts go along with it.
            let place = Self.spaces(in: moved[..<at]).count
            return place == Self.spaces(in: rows[..<source]).count ? nil : .space(id, to: place)
        case .account(let id):
            // Above the first Space, it goes first in that one.
            let space = Self.spaces(in: moved[..<at]).last ?? Self.spaces(in: moved[...]).first
            let rest = moved[(at + 1)...].drop { row in
                // Only above the first Space is there a Space's name to go past.
                if case .space(let next) = row { next == space } else { false }
            }
            let next: Account.ID? = if case .account(let next)? = rest.first { next } else { nil }
            let change = Change.account(id, space: space, before: next)
            return change == placeNow(of: id, at: source) ? nil : change
        case .empty:
            return nil
        }
    }

    private func placeNow(of id: Account.ID, at index: Int) -> Change {
        let next: Account.ID? = if case .account(let next)? = rows[(index + 1)...].first { next } else { nil }
        return .account(id, space: Self.spaces(in: rows[..<index]).last, before: next)
    }

    private static func spaces(in rows: ArraySlice<Row>) -> [String] {
        rows.compactMap { if case .space(let id) = $0 { id } else { nil } }
    }

    /// The rows once `change` is made, for the list to show until the engine has it.
    func applying(_ change: Change) -> [Row] {
        var rows = rows
        switch change {
        case .space(let id, let place):
            var groups = Self.groups(rows)
            guard let from = groups.firstIndex(where: { $0.first == .space(id) }) else { return rows }
            let group = groups.remove(at: from)
            groups.insert(group, at: min(place, groups.count))
            return groups.flatMap(\.self)
        case .account(let id, let space, let next):
            rows.removeAll { $0 == .account(id) }
            guard let space else {
                rows.insert(.account(id), at: next.flatMap { rows.firstIndex(of: .account($0)) } ?? rows.count)
                return rows
            }
            return Self.groups(rows).flatMap { group -> [Row] in
                var group = group.filter { if case .empty = $0 { false } else { true } }
                if group.first == .space(space) {
                    group.insert(.account(id), at: next.flatMap { group.firstIndex(of: .account($0)) } ?? group.count)
                }
                if group.count == 1, case .space(let emptied)? = group.first { group.append(.empty(emptied)) }
                return group
            }
        }
    }

    /// Each Space's row with the ones under it.
    private static func groups(_ rows: [Row]) -> [[Row]] {
        rows.reduce(into: []) { groups, row in
            if case .space = row { groups.append([row]) } else if !groups.isEmpty { groups[groups.count - 1].append(row) }
        }
    }
}
