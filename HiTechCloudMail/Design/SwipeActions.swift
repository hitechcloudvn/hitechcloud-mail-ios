import SwiftUI
import UIKit

/// One button behind a swiped row: a 20 pt glyph over a short label, on its role's colour,
/// with the full name for VoiceOver. (Ported from DIA's swipe actions.)
struct SwipeAction: Identifiable {
    /// The colour says what the action does, the same on every list.
    enum Role {
        /// Done: out of the inbox.
        case done
        /// Snooze: back later.
        case snooze
        /// Move to trash, Delete forever.
        case destructive
        /// Mark as read or unread.
        case read
        /// Star or unstar.
        case star

        var tint: Color {
            switch self {
            case .done: .accentMint
            case .snooze: .accentAmber
            case .destructive: .accentRose
            case .read: .accentSky
            case .star: .accent
            }
        }
    }

    let id: String
    let icon: HiTechCloudMailIcon
    let title: LocalizedStringKey
    let accessibilityName: LocalizedStringKey
    let role: Role
    /// It takes the row out of its list: the row slides on out the way it was swiped and its
    /// room closes, then the action runs.
    var leaves: Bool
    /// What the button, a full swipe and VoiceOver's action run.
    var run: () -> Void

    init(
        id: String,
        icon: HiTechCloudMailIcon,
        title: LocalizedStringKey,
        accessibilityName: LocalizedStringKey? = nil,
        role: Role,
        leaves: Bool = false,
        run: @escaping () -> Void
    ) {
        self.id = id
        self.icon = icon
        self.title = title
        self.accessibilityName = accessibilityName ?? title
        self.role = role
        self.leaves = leaves
        self.run = run
    }

    /// A menu a tap opens in place of running it (the preview in Settings).
    var menu: AnyView?
}

extension View {
    /// The row's swipe actions as VoiceOver custom actions.
    func swipeAccessibilityActions(_ actions: [SwipeAction]) -> some View {
        accessibilityActions {
            ForEach(actions) { action in
                Button(action.accessibilityName, action: action.run)
            }
        }
    }

    /// Swipes this row both ways to its actions (`SwipeActionsRow`), with them as VoiceOver
    /// actions too. `leading` runs from the leading edge in, `trailing` from the content out
    /// (the outermost last); a full swipe runs the outermost one where allowed. `edgeInset`
    /// keeps the buttons off the screen's edge. With `rest`, the row opens by itself to show the
    /// buttons of that side, and again after a swipe (the preview in Settings).
    func swipeRow(
        id: String,
        openRow: Binding<String?>,
        leading: [SwipeAction] = [],
        trailing: [SwipeAction] = [],
        fullSwipeLeading: Bool = false,
        fullSwipeTrailing: Bool = false,
        edgeInset: CGFloat = SwipeMetrics.edgeInset,
        rest: HorizontalEdge? = nil
    ) -> some View {
        SwipeActionsRow(
            id: id,
            openRow: openRow,
            leading: leading,
            trailing: trailing,
            fullSwipeLeading: fullSwipeLeading,
            fullSwipeTrailing: fullSwipeTrailing,
            edgeInset: edgeInset,
            rest: rest
        ) {
            swipeAccessibilityActions(leading + trailing)
        }
    }
}

extension View {
    /// Takes a sideways drag and does nothing with it, so a row with no swipe actions does
    /// not open when swiped.
    func ignoresSwipes() -> some View {
        gesture(HorizontalPan(isEnabled: true, handle: { _ in }))
    }
}

/// The swipe's sizes and decisions, apart from the view so they can be tested.
nonisolated enum SwipeMetrics {
    /// A button at full width, and the space between two.
    static let buttonWidth: CGFloat = 72
    static let buttonGap: CGFloat = 6
    /// From the row's content to the nearest button.
    static let contentGap: CGFloat = 12
    /// From the row's top and bottom.
    static let verticalInset: CGFloat = 4
    /// From the screen's edge, the list's rows running edge to edge.
    static let edgeInset: CGFloat = 8

    /// How far the row moves to show `count` buttons at full width.
    static func openDistance(count: Int, edgeInset: CGFloat) -> CGFloat {
        let n = CGFloat(count)
        return n * buttonWidth + (n - 1) * buttonGap + contentGap + edgeInset
    }

    /// Past this, a full swipe runs the outermost action: about 60% of the row, and always
    /// well past the open row.
    static func fullThreshold(width: CGFloat, count: Int, edgeInset: CGFloat) -> CGFloat {
        max(width * 0.6, openDistance(count: count, edgeInset: edgeInset) + 48)
    }

    /// The buttons share what is out: at full width 72 and 6 apart; less out, narrower and
    /// closer (down to a gap of an eighth of the width).
    static func buttonSize(available: CGFloat, count: Int) -> (width: CGFloat, gap: CGFloat) {
        let n = CGFloat(count)
        let width = (available - (n - 1) * buttonGap) / n
        if width >= buttonGap * 8 { return (width, buttonGap) }
        let narrow = available / (n + (n - 1) / 8)
        return (narrow, narrow / 8)
    }

    /// Follows the finger up to the actions (to the row's width where a full swipe runs
    /// one), then rubber-bands. `count` is the buttons on the side being swiped to.
    static func resisted(_ raw: CGFloat, width: CGFloat, count: Int, canFullSwipe: Bool, edgeInset: CGFloat) -> CGFloat {
        let sign: CGFloat = raw > 0 ? 1 : -1
        let distance = abs(raw)
        guard count > 0 else { return sign * rubberBand(distance, dimension: width) }
        let free = canFullSwipe ? width : openDistance(count: count, edgeInset: edgeInset)
        guard distance > free else { return raw }
        return sign * (free + rubberBand(distance - free, dimension: width))
    }

    /// Ever slower the further it goes, never past `dimension`.
    static func rubberBand(_ distance: CGFloat, dimension: CGFloat) -> CGFloat {
        let dimension = max(dimension, 1)
        return (1 - 1 / (distance * 0.55 / dimension + 1)) * dimension
    }

    /// How far a row leaving its list slides, so its button ends `edgeInset` from both edges.
    static func leaveDistance(width: CGFloat, edgeInset: CGFloat) -> CGFloat {
        width + contentGap - edgeInset
    }

    /// A leaving row slides out for `leaveSlide`; from `leaveCloseDelay` on, its room closes
    /// over `leaveClose`.
    static let leaveSlide: TimeInterval = 0.2
    static let leaveCloseDelay: TimeInterval = 0.13
    static let leaveClose: TimeInterval = 0.23
    /// Under Reduce Motion it only fades.
    static let leaveFade: TimeInterval = 0.2

    /// The whole way out, after which the action runs.
    static func leaveTime(reduceMotion: Bool) -> TimeInterval {
        reduceMotion ? leaveFade : leaveCloseDelay + leaveClose
    }

    /// Where a row goes when the finger lets go.
    enum Release: Equatable {
        case close
        /// Held open, the buttons showing at this offset.
        case open(CGFloat)
        /// Past the full swipe's threshold: the outermost action runs.
        case run
    }

    /// Let go past the threshold, it runs; else it opens when (with the flick's momentum)
    /// it is past half way, and closes otherwise.
    static func release(offset: CGFloat, velocity: CGFloat, count: Int, isPastThreshold: Bool, edgeInset: CGFloat) -> Release {
        if isPastThreshold { return .run }
        let projected = offset + velocity * 0.15
        let open = openDistance(count: count, edgeInset: edgeInset)
        if count == 0 || offset == 0 || projected.sign != offset.sign || abs(projected) < open / 2 {
            return .close
        }
        return .open(offset > 0 ? open : -open)
    }
}

/// A row that swipes both ways to its actions, Mail style. The row follows the finger and
/// the buttons grow in from the edge, their labels fading in at full width; let go under
/// half way and it springs back. A full swipe runs the outermost action. One row is open
/// at a time (`openRow`); a tap on the open row closes it.
struct SwipeActionsRow<Content: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let id: String
    @Binding var openRow: String?
    /// From the leading edge in: the outermost first.
    let leading: [SwipeAction]
    /// From the content out: the outermost last.
    let trailing: [SwipeAction]
    /// A full swipe right runs `leading.first`.
    let fullSwipeLeading: Bool
    /// A full swipe left runs `trailing.last`.
    let fullSwipeTrailing: Bool
    var edgeInset: CGFloat = SwipeMetrics.edgeInset
    var rest: HorizontalEdge?
    @ViewBuilder let content: Content

    /// Positive with the leading actions out, negative with the trailing.
    @State private var offset: CGFloat = 0
    @State private var dragOrigin: CGFloat = 0
    @State private var isDragging = false
    @State private var width: CGFloat = 0
    /// Past the full swipe's threshold: the outermost action covers the rest.
    @State private var isPastThreshold = false
    @State private var thresholdCrossings = 0
    /// The action taking the row out of its list, from the moment it is chosen.
    @State private var leaving: SwipeAction.ID?
    @State private var departures = 0
    /// 0 to 1 as a leaving row's room closes.
    @State private var closed: CGFloat = 0
    /// Under Reduce Motion, the leaving row fades where it is.
    @State private var isFaded = false

    var body: some View {
        content
            // The whole row starts a swipe, its gaps too.
            .contentShape(.interaction, .rect)
            // A tap on the open row closes it instead of opening the thread.
            .overlay {
                if offset != 0, leaving == nil {
                    Color.clear
                        .contentShape(.rect)
                        .onTapGesture { close() }
                        .accessibilityHidden(true)
                }
            }
            .offset(x: offset)
            .modifier(ClosingRoom(closed: closed))
            .background { actionsLayer }
            .opacity(isFaded ? 0 : 1)
            .allowsHitTesting(leaving == nil)
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
            // Only toward a side with actions (or back from an open one), so a swipe the
            // row has no use for goes to whatever is around it.
            .gesture(HorizontalPan(
                isEnabled: leaving == nil && (!leading.isEmpty || !trailing.isEmpty),
                allowsRight: !leading.isEmpty || offset < 0,
                allowsLeft: !trailing.isEmpty || offset > 0,
                handle: handlePan
            ))
            .sensoryFeedback(.impact(weight: .medium), trigger: thresholdCrossings)
            .sensoryFeedback(.impact(weight: .light), trigger: departures)
            .onChange(of: openRow) { _, row in
                if row != id, offset != 0, !isDragging, leaving == nil { settle(to: 0) }
            }
            .onChange(of: resting?.actions) {
                if rest != nil, !isDragging { settle(to: 0) }
            }
            .task(id: resting) { await openAtRest() }
            #if DEBUG
            .onChange(of: openRow, initial: true) { _, row in openForDemo(row) }
            #endif
    }

    // MARK: Rest

    /// What opens the row by itself: its buttons, once it is closed and let go.
    private struct Resting: Equatable {
        let isClosed: Bool
        let actions: [SwipeAction.ID]
    }

    private var resting: Resting? {
        guard let rest else { return nil }
        let isClosed = offset == 0 && !isDragging && width > 0
        return Resting(isClosed: isClosed, actions: (rest == .leading ? leading : trailing).map(\.id))
    }

    private func openAtRest() async {
        guard let rest, let resting, resting.isClosed, !resting.actions.isEmpty else { return }
        // Long enough to see the row as it is before its buttons.
        guard (try? await Task.sleep(for: .seconds(0.7))) != nil else { return }
        let distance = SwipeMetrics.openDistance(count: resting.actions.count, edgeInset: edgeInset)
        settle(to: rest == .leading ? distance : -distance)
        openRow = id
    }

    // MARK: Buttons

    /// Always in the hierarchy (never inserted or removed by a transition): it draws
    /// nothing at rest and follows `offset` frame by frame, through the settle spring too.
    private var actionsLayer: some View {
        SwipeActionsLayer(
            offset: offset,
            stretch: isPastThreshold ? 1 : 0,
            labels: leaving == nil ? 1 : 0,
            leading: shown(leading),
            trailing: shown(trailing),
            edgeInset: edgeInset,
            tap: tap
        )
    }

    /// A leaving row keeps only the button that takes it out.
    private func shown(_ actions: [SwipeAction]) -> [SwipeAction] {
        guard let leaving, actions.contains(where: { $0.id == leaving }) else { return actions }
        return actions.filter { $0.id == leaving }
    }

    private func actions(towards offset: CGFloat) -> [SwipeAction] {
        offset > 0 ? leading : trailing
    }

    private func canFullSwipe(towards offset: CGFloat) -> Bool {
        offset > 0 ? fullSwipeLeading : fullSwipeTrailing
    }

    // MARK: Dragging

    private func handlePan(_ phase: HorizontalPan.Phase) {
        switch phase {
        case .began:
            isDragging = true
            dragOrigin = offset
            if openRow != id { openRow = id }
        case .changed(let translation):
            track(dragOrigin + translation)
        case .ended(let velocity):
            isDragging = false
            release(velocity: velocity)
        case .cancelled:
            isDragging = false
            close()
        }
    }

    private func track(_ raw: CGFloat) {
        let actions = actions(towards: raw)
        let canFullSwipe = canFullSwipe(towards: raw)
        offset = SwipeMetrics.resisted(raw, width: width, count: actions.count, canFullSwipe: canFullSwipe, edgeInset: edgeInset)
        let threshold = SwipeMetrics.fullThreshold(width: width, count: actions.count, edgeInset: edgeInset)
        let past = canFullSwipe && !actions.isEmpty && abs(offset) >= threshold
        if past != isPastThreshold {
            // Once at the threshold, and again on the way back under it.
            thresholdCrossings += 1
            withAnimation(thresholdMotion) { isPastThreshold = past }
        }
    }

    private func release(velocity: CGFloat) {
        let actions = actions(towards: offset)
        switch SwipeMetrics.release(
            offset: offset, velocity: velocity, count: actions.count,
            isPastThreshold: isPastThreshold, edgeInset: edgeInset
        ) {
        case .run:
            let action = offset < 0 ? trailing.last : leading.first
            if let action { take(action) } else { close() }
        case .open(let target):
            settle(to: target)
            openRow = id
        case .close:
            close()
        }
    }

    private func tap(_ action: SwipeAction) {
        guard leaving == nil else { return }
        take(action)
    }

    /// Runs `action`: at once with the row springing back, or once the row is out.
    private func take(_ action: SwipeAction) {
        if action.leaves {
            leave(with: action)
        } else {
            close()
            action.run()
        }
    }

    /// The row slides on out, its button over the whole of it, and its room closes. The
    /// action runs then, whether or not the row is still on screen.
    private func leave(with action: SwipeAction) {
        departures += 1
        // The button's icon and word go before its room is too short for them.
        withAnimation(.easeOut(duration: 0.11).delay(0.1)) { leaving = action.id }
        if openRow == id { openRow = nil }
        if reduceMotion {
            withAnimation(.easeOut(duration: SwipeMetrics.leaveFade)) { isFaded = true }
        } else {
            let way: CGFloat = offset < 0 ? -1 : 1
            withAnimation(.easeOut(duration: SwipeMetrics.leaveSlide)) {
                offset = way * SwipeMetrics.leaveDistance(width: width, edgeInset: edgeInset)
                isPastThreshold = true
            }
            withAnimation(.easeInOut(duration: SwipeMetrics.leaveClose).delay(SwipeMetrics.leaveCloseDelay)) {
                closed = 1
            }
        }
        let wait = SwipeMetrics.leaveTime(reduceMotion: reduceMotion)
        Task {
            try? await Task.sleep(for: .seconds(wait))
            action.run()
            // Still listed (the action was refused): the row comes back.
            try? await Task.sleep(for: .seconds(1))
            comeBack()
        }
    }

    private func comeBack() {
        guard leaving != nil else { return }
        withAnimation(motion) {
            leaving = nil
            offset = 0
            isPastThreshold = false
            closed = 0
            isFaded = false
        }
    }

    private func close() {
        settle(to: 0)
        if openRow == id { openRow = nil }
    }

    private func settle(to target: CGFloat) {
        withAnimation(motion) {
            offset = target
            isPastThreshold = false
        }
    }

    /// The list's spring; a plain short ease under Reduce Motion.
    private var motion: Animation {
        reduceMotion ? .easeOut(duration: 0.2) : .spring(duration: 0.35, bounce: 0.1)
    }

    /// Crossing the full swipe's threshold: the outermost button takes over (or lets go)
    /// quickly, without a bounce, its icon and label moving to the content's side (or back
    /// to the middle).
    private var thresholdMotion: Animation {
        reduceMotion ? .easeOut(duration: 0.15) : .spring(duration: 0.28, bounce: 0)
    }

    #if DEBUG
    /// `-SwipeDemo leading|trailing|full`, for screenshots: the row the list marks open at
    /// launch shows its buttons (`full`: a full swipe left, held past the threshold).
    private func openForDemo(_ row: String?) {
        guard row == id, offset == 0, !isDragging, let demo = DemoLaunch.string("SwipeDemo") else { return }
        Task {
            // Once the row has its width.
            try? await Task.sleep(for: .seconds(1))
            switch demo {
            case "leading":
                settle(to: SwipeMetrics.openDistance(count: leading.count, edgeInset: edgeInset))
            case "full":
                settle(to: -width * 0.75)
                withAnimation(thresholdMotion) { isPastThreshold = true }
            default:
                settle(to: -SwipeMetrics.openDistance(count: trailing.count, edgeInset: edgeInset))
            }
        }
    }
    #endif
}

/// Closes the room of a row leaving its list, from its foot up.
private struct ClosingRoom: ViewModifier {
    let closed: CGFloat

    func body(content: Content) -> some View {
        ClosingLayout(closed: closed) { content }
    }
}

/// Its one view at its own size, in `closed` less of its height.
private struct ClosingLayout: Layout {
    var closed: CGFloat

    var animatableData: CGFloat {
        get { closed }
        set { closed = newValue }
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let size = subviews.first?.sizeThatFits(proposal) else { return .zero }
        return CGSize(width: size.width, height: size.height * (1 - min(max(closed, 0), 1)))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        // At rest, all the height it was given; closing, its own height all along.
        let height = closed > 0 ? proposal.height : bounds.height
        subviews.first?.place(at: bounds.origin, proposal: ProposedViewSize(width: bounds.width, height: height))
    }
}

/// The buttons behind a `SwipeActionsRow`. `Animatable`, so SwiftUI redraws it with every
/// in-between `offset` while the row springs open or shut, and each button's width, icon
/// and label follow the row on screen instead of jumping to where the spring will end up.
///
/// `stretch` animates one level down (`SwipeActionsStack`): the finger moves `offset`
/// without animation on every frame, which would cut short a spring the two shared, so the
/// full swipe's own spring runs on there while the row keeps following the finger.
private struct SwipeActionsLayer: View, Animatable {
    var offset: CGFloat
    let stretch: CGFloat
    /// The buttons' icons and words: 0 as a row leaves.
    let labels: CGFloat
    let leading: [SwipeAction]
    let trailing: [SwipeAction]
    let edgeInset: CGFloat
    let tap: (SwipeAction) -> Void

    var animatableData: CGFloat {
        get { offset }
        set { offset = newValue }
    }

    var body: some View {
        SwipeActionsStack(
            offset: offset,
            stretch: stretch,
            labels: labels,
            leading: leading,
            trailing: trailing,
            edgeInset: edgeInset,
            tap: tap
        )
    }
}

/// Lays the buttons out for a given `offset` and `stretch`, redrawn with every in-between
/// `stretch` as a full swipe takes over or lets go.
private struct SwipeActionsStack: View, Animatable {
    let offset: CGFloat
    /// 0 to 1 as a full swipe stretches the outermost button over the rest.
    var stretch: CGFloat
    let labels: CGFloat
    let leading: [SwipeAction]
    let trailing: [SwipeAction]
    let edgeInset: CGFloat
    let tap: (SwipeAction) -> Void

    var animatableData: CGFloat {
        get { stretch }
        set { stretch = newValue }
    }

    var body: some View {
        let edge: HorizontalEdge = offset > 0 ? .leading : .trailing
        let actions = edge == .leading ? leading : trailing
        let available = max(0, abs(offset) - SwipeMetrics.contentGap - edgeInset)
        let alignment: Alignment = edge == .leading ? .leading : .trailing
        // A spring may carry it a hair past either end.
        let progress = min(max(stretch, 0), 1)
        ZStack(alignment: alignment) {
            if available > 0, !actions.isEmpty {
                let (width, gap) = SwipeMetrics.buttonSize(available: available, count: actions.count)
                ForEach(Array(actions.enumerated()), id: \.element.id) { index, action in
                    // 0 is the outermost, at the row's edge.
                    let outer = edge == .leading ? index : actions.count - 1 - index
                    let stretch = outer == 0 ? progress : 0
                    SwipeButton(
                        action: action,
                        width: width + (available - width) * stretch,
                        stretch: stretch,
                        labels: labels,
                        edge: edge
                    ) {
                        tap(action)
                    }
                    .padding(edge == .leading ? .leading : .trailing, CGFloat(outer) * (width + gap) * (1 - progress))
                    .zIndex(outer == 0 ? 1 : 0)
                }
                .transition(.identity)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: alignment)
        .padding(edge == .leading ? .leading : .trailing, edgeInset)
        .padding(.vertical, SwipeMetrics.verticalInset)
    }
}

/// A swipe button: full height less 4 each way, a capsule (so a narrow button stays one),
/// the icon over its Caption label in On Accent. Stretched by a full swipe, the icon and a
/// Footnote-sized label sit side by side, 20 in from the content's side.
///
/// Everything follows the button's width (which `SwipeActionsLayer` animates frame by
/// frame), so it tracks the finger both ways and the settle spring carries it on: while
/// narrow the icon sits in the middle, growing from half size to full by `iconFullWidth`;
/// from `labelStartWidth` to full width the label fades in and the icon rises to its place
/// above it. Under Reduce Motion the icon only fades in.
private struct SwipeButton: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let action: SwipeAction
    let width: CGFloat
    /// 0 to 1 as a full swipe stretches it.
    let stretch: CGFloat
    let labels: CGFloat
    let edge: HorizontalEdge
    let tap: () -> Void

    /// The label's natural size at Caption, for where the icon and label sit.
    @State private var labelSize = CGSize(width: 40, height: 16)

    private static var iconSize: CGFloat { 20 }
    private static var labelGap: CGFloat { 4 }
    /// Icon to label, side by side.
    private static var sideGap: CGFloat { 6 }
    /// From the content's side of the stretched button.
    private static var stretchedInset: CGFloat { 20 }
    /// Footnote over Caption (13 over 12); both Geist Medium as the label is scaled.
    private static var stretchedLabelScale: CGFloat {
        HiTechCloudMailTextStyle.footnote.size / HiTechCloudMailTextStyle.caption.size
    }
    /// The glyph with 8 either side.
    private static var iconFullWidth: CGFloat { iconSize + 16 }
    /// The label shows from here to the full width.
    private static var labelStartWidth: CGFloat { 56 }
    private static var labelFullWidth: CGFloat { SwipeMetrics.buttonWidth }

    var body: some View {
        Button(action: tap) {
            // The icon and label stay in the hierarchy at their own natural size (never
            // truncated, never re-laid out by the button's width); the button's shape clips
            // them and only opacity, scale and offset change as it grows or stretches.
            ZStack {
                Icon(action.icon, size: Self.iconSize)
                    .scaleEffect(iconScale)
                    .opacity(reduceMotion ? lerp(grown, 1) : 1)
                    .offset(x: iconX, y: iconY)
                Text(action.title)
                    .hitechcloudmailText(.caption)
                    .lineLimit(1)
                    .fixedSize()
                    .onGeometryChange(for: CGSize.self) { $0.size } action: { labelSize = $0 }
                    .scaleEffect(lerp(1, Self.stretchedLabelScale))
                    .opacity(lerp(labelShown, 1))
                    .offset(x: labelX, y: labelY)
            }
            .foregroundStyle(Color.onAccent)
            .opacity(labels)
            .frame(width: max(width, 0))
            // Shorter than its icon and label too, as a leaving row closes.
            .frame(minHeight: 0, maxHeight: .infinity)
            // One layer, so the icon's image layer clips with the label.
            .compositingGroup()
            .clipShape(.capsule)
            .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .background(action.role.tint, in: .capsule)
        .overlay {
            if let menu = action.menu {
                Menu { menu } label: { Color.clear.contentShape(.capsule) }
            }
        }
        .accessibilityLabel(Text(action.accessibilityName))
    }

    private func lerp(_ from: CGFloat, _ to: CGFloat) -> CGFloat {
        from + (to - from) * stretch
    }

    /// The label moves straight from its stacked place to its stretched one; the icon rides
    /// along with it, first out to the side (`sideways`) and only then down into line
    /// (`downward`), so it never crosses the label on the way.
    private var labelX: CGFloat { lerp(0, stretchedLabelX) }
    private var labelY: CGFloat { lerp(stackedLabelY, 0) }

    private var iconX: CGFloat {
        let sideways = 1 - pow(1 - stretch, 3)
        return labelX + (stretchedIconX - stretchedLabelX) * sideways
    }

    private var iconY: CGFloat {
        let downward = pow(stretch, 3)
        return labelY + (stackedIconY - stackedLabelY) * (1 - downward)
    }

    private var iconScale: CGFloat {
        reduceMotion ? 1 : lerp(0.5 + 0.5 * grown, 1)
    }

    // Offsets from the button's centre.

    /// Centred in the button until the label comes, then above it.
    private var stackedIconY: CGFloat {
        reduceMotion ? -(labelSize.height + Self.labelGap) / 2 : -labelShown * (labelSize.height + Self.labelGap) / 2
    }

    private var stackedLabelY: CGFloat {
        (Self.iconSize + Self.labelGap) / 2
    }

    /// Side by side, the pair's content-side end `stretchedInset` in.
    private var stretchedLabelWidth: CGFloat {
        labelSize.width * Self.stretchedLabelScale
    }

    private var stretchedIconX: CGFloat {
        let half = max(width, 0) / 2
        let fromEdge = Self.stretchedInset + Self.iconSize / 2
        // Trailing actions: the pair hugs the left, icon first; leading: the right, the
        // label last.
        return edge == .trailing
            ? -half + fromEdge
            : half - Self.stretchedInset - stretchedLabelWidth - Self.sideGap - Self.iconSize / 2
    }

    private var stretchedLabelX: CGFloat {
        let half = max(width, 0) / 2
        return edge == .trailing
            ? -half + Self.stretchedInset + Self.iconSize + Self.sideGap + stretchedLabelWidth / 2
            : half - Self.stretchedInset - stretchedLabelWidth / 2
    }

    /// 0 to 1 as the button widens to fit the icon.
    private var grown: CGFloat {
        min(max(width / Self.iconFullWidth, 0), 1)
    }

    /// 0 to 1 as the button widens from where the label starts to full.
    private var labelShown: CGFloat {
        let span = Self.labelFullWidth - Self.labelStartWidth
        return min(max((width - Self.labelStartWidth) / span, 0), 1)
    }
}

/// A pan that only starts when the drag is clearly horizontal, so vertical scrolling, taps
/// and the long-press menu work as before. The scroll view's own pan waits for it to fail.
private struct HorizontalPan: UIGestureRecognizerRepresentable {
    enum Phase {
        case began
        case changed(CGFloat)
        case ended(velocity: CGFloat)
        case cancelled
    }

    var isEnabled: Bool
    /// A drag toward the trailing edge (right) or the leading one may start it.
    var allowsRight = true
    var allowsLeft = true
    let handle: (Phase) -> Void

    func makeCoordinator(converter: CoordinateSpaceConverter) -> Coordinator {
        Coordinator()
    }

    func makeUIGestureRecognizer(context: Context) -> UIPanGestureRecognizer {
        let pan = UIPanGestureRecognizer()
        pan.maximumNumberOfTouches = 1
        pan.delegate = context.coordinator
        return pan
    }

    func updateUIGestureRecognizer(_ recognizer: UIPanGestureRecognizer, context: Context) {
        recognizer.isEnabled = isEnabled
        context.coordinator.allowsRight = allowsRight
        context.coordinator.allowsLeft = allowsLeft
    }

    func handleUIGestureRecognizerAction(_ recognizer: UIPanGestureRecognizer, context: Context) {
        switch recognizer.state {
        case .began:
            handle(.began)
            handle(.changed(recognizer.translation(in: recognizer.view).x))
        case .changed:
            handle(.changed(recognizer.translation(in: recognizer.view).x))
        case .ended:
            handle(.ended(velocity: recognizer.velocity(in: recognizer.view).x))
        case .cancelled, .failed:
            handle(.cancelled)
        default:
            break
        }
    }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        var allowsRight = true
        var allowsLeft = true

        func gestureRecognizerShouldBegin(_ recognizer: UIGestureRecognizer) -> Bool {
            guard let pan = recognizer as? UIPanGestureRecognizer else { return false }
            let translation = pan.translation(in: pan.view)
            let motion = translation == .zero ? pan.velocity(in: pan.view) : translation
            guard abs(motion.x) > abs(motion.y) * 1.5 else { return false }
            // Right to left (RTL flips what "leading" means, not the finger).
            let rightward = pan.view?.effectiveUserInterfaceLayoutDirection == .rightToLeft ? motion.x < 0 : motion.x > 0
            return rightward ? allowsRight : allowsLeft
        }

        func gestureRecognizer(_ recognizer: UIGestureRecognizer, shouldBeRequiredToFailBy other: UIGestureRecognizer) -> Bool {
            other is UIPanGestureRecognizer && other.view is UIScrollView
        }
    }
}
