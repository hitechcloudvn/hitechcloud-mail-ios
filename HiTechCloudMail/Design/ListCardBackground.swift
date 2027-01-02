import SwiftUI

/// A system list's row as a piece of a `GroupCard`: rounded where the card starts and ends, so
/// one list, which rows can be dragged across, looks like several cards.
struct ListCardBackground: View {
    let isFirst: Bool
    let isLast: Bool
    /// Asks for something, as an account signed out.
    var isAmber = false
    private static let radius: CGFloat = 18

    var body: some View {
        let shape = UnevenRoundedRectangle(
            topLeadingRadius: isFirst ? Self.radius : 0, bottomLeadingRadius: isLast ? Self.radius : 0,
            bottomTrailingRadius: isLast ? Self.radius : 0, topTrailingRadius: isFirst ? Self.radius : 0
        )
        shape
            .fill(Color.surfaceHover)
            .overlay { if isAmber { shape.fill(Color.accentAmber.opacity(0.14)) } }
            .overlay(alignment: .top) {
                if !isFirst { Divider().overlay(Color.borderSubtle) }
            }
            .overlay {
                // Between two rows, the card's border has only its sides.
                shape.strokeBorder(Color.borderSubtle)
                    .padding(.top, isFirst ? 0 : -Self.radius)
                    .padding(.bottom, isLast ? 0 : -Self.radius)
            }
            .clipped()
    }
}
