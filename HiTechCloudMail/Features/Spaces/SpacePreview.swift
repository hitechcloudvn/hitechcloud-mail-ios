import SwiftUI

/// A Space as it shows in the switcher, following its name, icon and colour as they change. What it
/// says is in the fields under it.
struct SpacePreview: View {
    let name: String
    let icon: String?
    let color: String?

    var body: some View {
        let tint = SpaceTint(color)
        HStack(spacing: 8) {
            SpaceGlyph(icon: icon, name: name, size: 22)
                .foregroundStyle(tint.ink)
            Group {
                if name.isEmpty { Text("Name") } else { Text(verbatim: name) }
            }
            .hitechcloudmailText(.subheadMedium)
            .foregroundStyle(name.isEmpty ? Color.textFaint : Color.textPrimary)
            .lineLimit(1)
        }
        .padding(.leading, SpaceRow.nameLead)
        .padding(.trailing, SpaceRow.nameEnd)
        .frame(minHeight: 54)
        .background(tint.wash, in: .capsule)
        .frame(maxWidth: .infinity)
        .padding(.top, 8)
        .padding(.bottom, 20)
        .animation(.smooth(duration: 0.25), value: color)
        .accessibilityHidden(true)
    }
}
