import SwiftUI
import UIKit

/// Whether the phone's drawer is open, and how far a finger has pulled it.
@Observable
final class PhoneDrawerState {
    private(set) var isOpen = false
    /// The finger's way so far, towards the trailing edge: out of the edge while closed, back
    /// (below 0) while open. Nil with no finger on it.
    private(set) var pull: CGFloat?
    /// The panel's width, its margins included.
    fileprivate(set) var width: CGFloat = RegularColumnWidths.sidebarWidth + 16

    /// A finger let go this far along, or a flick this fast, takes it the rest of the way.
    nonisolated static let threshold: CGFloat = 0.35
    nonisolated static let flick: CGFloat = 400

    /// On screen, a finger pulling it out included.
    var isShown: Bool { isOpen || pull != nil }

    /// 0 closed, 1 open: how dark the page under it is.
    var progress: CGFloat { 1 + offset / max(width, 1) }

    /// The panel's place, from open.
    var offset: CGFloat {
        guard let pull else { return 0 }
        return isOpen ? max(-width, min(0, pull)) : min(0, -width + max(0, pull))
    }

    func open() {
        isOpen = true
        pull = nil
    }

    func close() {
        isOpen = false
        pull = nil
    }

    func drag(by distance: CGFloat) { pull = distance }

    /// The finger lifted at `velocity` (points a second, towards the trailing edge).
    func release(velocity: CGFloat) {
        guard pull != nil else { return }
        if Self.opens(wasOpen: isOpen, progress: progress, velocity: velocity) { open() } else { close() }
    }

    /// The system took the finger: back to where it was.
    func cancel() { pull = nil }

    nonisolated static func opens(wasOpen: Bool, progress: CGFloat, velocity: CGFloat) -> Bool {
        if velocity > flick { return true }
        if velocity < -flick { return false }
        return progress > (wasOpen ? 1 - threshold : threshold)
    }

    static func animation(reduceMotion: Bool) -> Animation {
        reduceMotion ? .easeInOut(duration: 0.2) : .smooth(duration: 0.35)
    }
}

/// The phone's mailboxes: the sidebar's content (`SidebarView`) on a panel of glass over the
/// page, which darkens under it. It comes with the search bar's menu glyph or a swipe from the
/// left edge, and goes with a choice, a tap beside it or a swipe back. While it is open
/// VoiceOver hears it alone.
struct PhoneDrawer: View {
    let drawer: PhoneDrawerState
    @Binding var list: ListChoice
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.layoutDirection) private var layoutDirection

    var body: some View {
        GeometryReader { proxy in
            let width = min(RegularColumnWidths.sidebarWidth, proxy.size.width - Self.leastBeside)
            ZStack(alignment: .topLeading) {
                if drawer.isShown {
                    Color.scrim
                        .ignoresSafeArea()
                        .opacity(drawer.progress)
                        .contentShape(.rect)
                        .onTapGesture(perform: close)
                        .gesture(closing)
                        .accessibilityLabel(Text("Hide sidebar"))
                        .accessibilityAddTraits(.isButton)
                        .transition(.opacity)
                    SidebarView(list: $list, closing: closing, hide: close)
                        .frame(width: width)
                        // Of the page's own colour, so the darkened mail under it does not
                        // grey its rows.
                        .glassEffect(.regular.tint(Color.bgList.opacity(0.8)), in: .rect(cornerRadius: 26))
                        .padding(Self.margin)
                        // The finger's way; fading in place under Reduce Motion once let go.
                        .offset(x: layoutDirection == .rightToLeft ? -drawer.offset : drawer.offset)
                        .transition(reduceMotion ? .opacity : .move(edge: .leading))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .accessibilityElement(children: .contain)
            .accessibilityAddTraits(drawer.isOpen ? .isModal : [])
            .accessibilityAction(.escape, close)
            .onChange(of: width, initial: true) { _, width in drawer.width = width + 2 * Self.margin }
        }
        // Nothing here takes a touch while it is closed.
        .allowsHitTesting(drawer.isOpen)
        .accessibilityHidden(!drawer.isOpen)
        .sensoryFeedback(.selection, trigger: drawer.isOpen)
    }

    /// Of the page left beside it.
    private static let leastBeside: CGFloat = 56
    private static let margin: CGFloat = 8

    private var closing: DrawerPan {
        DrawerPan(drawer: drawer, side: .panel, isRightToLeft: layoutDirection == .rightToLeft, reduceMotion: reduceMotion)
    }

    private func close() {
        withAnimation(PhoneDrawerState.animation(reduceMotion: reduceMotion)) { drawer.close() }
    }
}

extension View {
    /// A swipe from the left edge of this list pulls the drawer out.
    func opensDrawer(_ isEnabled: Bool) -> some View {
        modifier(OpensDrawer(isEnabled: isEnabled))
    }
}

private struct OpensDrawer: ViewModifier {
    let isEnabled: Bool
    @Environment(PhoneDrawerState.self) private var drawer: PhoneDrawerState?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.layoutDirection) private var layoutDirection

    func body(content: Content) -> some View {
        if let drawer {
            content.gesture(DrawerPan(
                drawer: drawer, side: .edge, isRightToLeft: layoutDirection == .rightToLeft,
                reduceMotion: reduceMotion, isEnabled: isEnabled
            ))
        } else {
            content
        }
    }
}

/// The finger that pulls the drawer: from the screen's leading edge out over a list, whose
/// scrolling and rows' swipes wait for it, or back over the open panel, only sideways, so the
/// panel's list still scrolls.
struct DrawerPan: UIGestureRecognizerRepresentable {
    enum Side { case edge, panel }

    let drawer: PhoneDrawerState
    let side: Side
    let isRightToLeft: Bool
    let reduceMotion: Bool
    var isEnabled = true

    func makeCoordinator(converter: CoordinateSpaceConverter) -> Coordinator { Coordinator() }

    func makeUIGestureRecognizer(context: Context) -> UIPanGestureRecognizer {
        let pan: UIPanGestureRecognizer = side == .edge ? UIScreenEdgePanGestureRecognizer() : UIPanGestureRecognizer()
        pan.maximumNumberOfTouches = 1
        pan.delegate = context.coordinator
        update(pan, context.coordinator)
        return pan
    }

    func updateUIGestureRecognizer(_ pan: UIPanGestureRecognizer, context: Context) {
        update(pan, context.coordinator)
    }

    private func update(_ pan: UIPanGestureRecognizer, _ coordinator: Coordinator) {
        pan.isEnabled = isEnabled
        (pan as? UIScreenEdgePanGestureRecognizer)?.edges = isRightToLeft ? .right : .left
        coordinator.side = side
        coordinator.isRightToLeft = isRightToLeft
    }

    func handleUIGestureRecognizerAction(_ pan: UIPanGestureRecognizer, context: Context) {
        let way: CGFloat = isRightToLeft ? -1 : 1
        switch pan.state {
        case .began, .changed:
            drawer.drag(by: pan.translation(in: pan.view?.window).x * way)
        case .ended:
            let velocity = pan.velocity(in: pan.view?.window).x * way
            withAnimation(PhoneDrawerState.animation(reduceMotion: reduceMotion)) { drawer.release(velocity: velocity) }
        case .cancelled, .failed:
            withAnimation(PhoneDrawerState.animation(reduceMotion: reduceMotion)) { drawer.cancel() }
        default:
            break
        }
    }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        var side = Side.edge
        var isRightToLeft = false

        func gestureRecognizerShouldBegin(_ recognizer: UIGestureRecognizer) -> Bool {
            guard side == .panel, let pan = recognizer as? UIPanGestureRecognizer else { return true }
            let speed = pan.velocity(in: pan.view)
            // Back towards the edge it came from.
            return abs(speed.x) > 1.5 * abs(speed.y) && (isRightToLeft ? speed.x > 0 : speed.x < 0)
        }

        func gestureRecognizer(_ recognizer: UIGestureRecognizer, shouldBeRequiredToFailBy other: UIGestureRecognizer) -> Bool {
            side == .edge && other is UIPanGestureRecognizer
        }
    }
}
