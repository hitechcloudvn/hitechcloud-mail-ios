import SwiftUI

/// The foot of the phone's thread: Reply, Reply all (when it reaches anyone else) and Forward,
/// each a capsule of Liquid Glass with its glyph and word. What else can be done to the thread
/// is in the bar over it.
struct ThreadReplyBar: View {
    let reply: () -> Void
    var replyAll: (() -> Void)?
    let forward: () -> Void

    var body: some View {
        // The words beside the glyphs, or under them where the three are too wide for that.
        ViewThatFits(in: .horizontal) {
            buttons(stacked: false)
            buttons(stacked: true)
        }
        .padding(.horizontal, FloatingChrome.margin)
        .padding(.bottom, 4)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private func buttons(stacked: Bool) -> some View {
        HStack(spacing: 8) {
            button("Reply", .reply, stacked: stacked, reply)
            if let replyAll { button("Reply all", .replyAll, stacked: stacked, replyAll) }
            button("Forward", .forward, stacked: stacked, forward)
        }
    }

    private func button(_ title: LocalizedStringKey, _ icon: HiTechCloudMailIcon, stacked: Bool, _ run: @escaping () -> Void) -> some View {
        let layout = stacked ? AnyLayout(VStackLayout(spacing: 2)) : AnyLayout(HStackLayout(spacing: 8))
        return Button(action: run) {
            layout {
                Icon(icon, size: 18)
                Text(title)
                    .hitechcloudmailText(stacked ? .caption : .subheadMedium)
                    .lineLimit(1)
                    .minimumScaleFactor(stacked ? 0.7 : 1)
                    .fixedSize(horizontal: !stacked, vertical: false)
            }
            .foregroundStyle(Color.textPrimary)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: 48)
            .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.interactive(), in: .capsule)
    }
}
