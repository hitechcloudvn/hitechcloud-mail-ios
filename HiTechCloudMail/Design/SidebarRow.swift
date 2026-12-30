import SwiftUI

/// The kit's iPad/Sidebar Row: an icon (or an account's avatar), the name and the count.
/// Selected, it sits on surface/selected with the accent for the icon, name and count (an
/// account's colour in its place, `accountTint`); otherwise the primary text color, the
/// count tertiary.
struct SidebarRow<Leading: View>: View {
    let title: Text
    var count = 0
    var isSelected = false
    /// The arrow after the name of a label with labels inside it.
    var fold: SidebarFold?
    let action: () -> Void
    @ViewBuilder let leading: () -> Leading
    @Environment(\.accountTint) private var accountTint
    @Environment(\.colorScheme) private var colorScheme

    private var accent: Color { accountTint ?? .accent }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                leading()
                    .foregroundStyle(isSelected ? accent : Color.textPrimary)
                title
                    .hitechcloudmailText(.body)
                    .foregroundStyle(isSelected ? accent : Color.textPrimary)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if let fold {
                    Button(action: fold.toggle) {
                        Icon(.down, size: 14)
                            .foregroundStyle(Color.textTertiary)
                            .rotationEffect(.degrees(fold.isFolded ? -90 : 0))
                            .frame(width: 44, height: 44)
                            .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    // A larger target than the arrow, without making the row taller.
                    .padding(-12)
                    .accessibilityHidden(true)
                }
                if count > 0 {
                    Text(count, format: .number)
                        .hitechcloudmailText(.subhead)
                        .foregroundStyle(isSelected ? accent : Color.textTertiary)
                }
            }
            .padding(.leading, 12)
            .padding(.trailing, 14)
            .padding(.vertical, 10)
            .background {
                if isSelected { RoundedRectangle(cornerRadius: 12).fill(Color.selected(tint: accountTint, in: colorScheme)) }
            }
            .contentShape(.rect(cornerRadius: 12))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityValue(fold.map { $0.isFolded ? Text("Folded") : Text("Open") } ?? Text(verbatim: ""))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityActions {
            if let fold { Button(fold.isFolded ? "Unfold" : "Fold", action: fold.toggle) }
        }
    }
}

/// Whether the labels inside a sidebar's label are hidden, and what its arrow does.
struct SidebarFold {
    let isFolded: Bool
    let toggle: () -> Void
}

extension SidebarRow where Leading == Icon {
    /// A row with a kit icon.
    init(icon: HiTechCloudMailIcon, title: Text, count: Int = 0, isSelected: Bool = false, action: @escaping () -> Void) {
        self.init(title: title, count: count, isSelected: isSelected, action: action) { Icon(icon) }
    }
}
