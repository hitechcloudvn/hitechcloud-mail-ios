import SwiftUI

/// Templates, the text styles and Link, in a Liquid Glass capsule over the keyboard. (Attach and
/// Send later are in the bar over the message.) A style that is on at the caret takes the accent on the selected fill.
struct FormattingBar: View {
    let editor: ComposeEditorModel
    /// The templates show in the keyboard's place.
    let showsTemplates: Bool
    let templates: () -> Void
    let link: () -> Void

    var body: some View {
        HStack(spacing: 1) {
            tool(.fileText, "Templates", isOn: showsTemplates, templates)
            tool(.bold, "Bold", isOn: editor.isBold) { editor.exec("bold") }
            tool(.italic, "Italic", isOn: editor.isItalic) { editor.exec("italic") }
            tool(.underline, "Underline", isOn: editor.isUnderlined) { editor.exec("underline") }
            tool(.bullets, "Bulleted list", isOn: editor.isBulleted) { editor.exec("insertUnorderedList") }
            tool(.link, "Link", isOn: editor.link != nil, link)
        }
        .padding(4)
        .glassEffect(.regular.interactive(), in: .capsule)
        .padding(.horizontal, 8)
        .padding(.bottom, 8)
    }

    private func tool(_ icon: HiTechCloudMailIcon, _ label: LocalizedStringKey, isOn: Bool, _ run: @escaping () -> Void) -> some View {
        Button(action: run) {
            face(icon, isOn: isOn)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(label))
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    private func face(_ icon: HiTechCloudMailIcon, isOn: Bool) -> some View {
        Icon(icon, size: 18)
            .foregroundStyle(isOn ? Color.accent : Color.textPrimary)
            // All fit an iPhone side by side; narrower, they share what there is.
            .frame(minWidth: 30, idealWidth: 48, maxWidth: 48, minHeight: 44, maxHeight: 44)
            .background(isOn ? Color.surfaceSelected : .clear, in: .capsule)
            .contentShape(.capsule)
    }
}
