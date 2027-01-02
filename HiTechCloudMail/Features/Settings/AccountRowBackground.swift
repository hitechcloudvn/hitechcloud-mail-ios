import SwiftUI

/// The piece of its Space's card behind an account, wherever it was dragged to.
struct AccountRowBackground: View {
    let row: AccountArrangement.Row
    let list: AccountRows
    let isAmber: Bool

    var body: some View {
        let edges = list.edges(of: row)
        ListCardBackground(isFirst: edges.isFirst, isLast: edges.isLast, isAmber: isAmber)
    }
}
