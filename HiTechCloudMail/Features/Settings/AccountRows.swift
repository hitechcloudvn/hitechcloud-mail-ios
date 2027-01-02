import Observation

/// The rows Settings › Accounts and Spaces shows: as last dragged, until the engine has them.
/// The backgrounds read it themselves: a system list does not draw again the rows it has just
/// moved, which would keep the corners of their old place.
@Observable
final class AccountRows {
    var rows: [AccountArrangement.Row] = []

    /// Whether an account starts, and ends, its Space's card.
    func edges(of row: AccountArrangement.Row) -> (isFirst: Bool, isLast: Bool) {
        guard let index = rows.firstIndex(of: row) else { return (true, true) }
        return (!isAccount(at: index - 1), !isAccount(at: index + 1))
    }

    private func isAccount(at index: Int) -> Bool {
        guard rows.indices.contains(index), case .account = rows[index] else { return false }
        return true
    }
}
