import SwiftUI

/// The kit's Section Header: an overline above a grouped list.
struct SectionHeader: View {
    let title: LocalizedStringKey
    /// Faint on a plain background; the iPad sidebar's glass needs `textTertiary` to read
    /// over the aurora behind it.
    var color: Color?
    @Environment(\.sectionHeaderColor) private var usual

    init(_ title: LocalizedStringKey, color: Color? = nil) {
        self.title = title
        self.color = color
    }

    var body: some View {
        Text(title)
            .hitechcloudmailText(.overline)
            .foregroundStyle(color ?? usual)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, 4)
            .padding(.top, 10)
            .accessibilityAddTraits(.isHeader)
    }
}

extension EnvironmentValues {
    /// The colour of the section headers of a page that asks for none of its own.
    @Entry var sectionHeaderColor = Color.textFaint
}
