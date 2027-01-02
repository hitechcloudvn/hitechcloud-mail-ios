import SwiftUI

/// The Letter (the name's first letter), then every icon, in 36 pt tiles; the one picked
/// on the colour's wash.
struct SpaceIconPicker: View {
    /// The Space's, for the Letter and the wash.
    let name: String
    let color: String?
    @Binding var icon: String?

    var body: some View {
        let tint = SpaceTint(color)
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 36, maximum: 36), spacing: 6)], alignment: .leading, spacing: 6) {
            tile(nil, tint: tint, label: Text("Letter", comment: "Spaces: the icon choice that shows the first letter of the Space's name."))
            ForEach(SpaceIcon.allCases) { choice in
                tile(choice.rawValue, tint: tint, label: choice.title)
            }
        }
        .padding(12)
    }

    private func tile(_ choice: String?, tint: SpaceTint, label: Text) -> some View {
        let isPicked = icon == choice
        return Button { icon = choice } label: {
            SpaceGlyph(icon: choice, name: name, size: 20)
                .foregroundStyle(isPicked ? tint.ink : Color.textSecondary)
                .frame(width: 36, height: 36)
                .background {
                    if isPicked { RoundedRectangle(cornerRadius: 10).fill(tint.wash) }
                }
                .contentShape(.rect(cornerRadius: 10))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityAddTraits(isPicked ? .isSelected : [])
    }
}
