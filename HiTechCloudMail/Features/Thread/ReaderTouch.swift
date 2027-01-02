import SwiftUI

/// Tells where the reader is touched, without taking part in the touch: a tapped link says
/// its address, never its place, whether the text is drawn natively or by the web view.
/// `nil` once the touch turns into something other than a tap.
struct ReaderTouch: UIGestureRecognizerRepresentable {
    let touched: (CGPoint?) -> Void

    func makeCoordinator(converter: CoordinateSpaceConverter) -> Coordinator {
        Coordinator()
    }

    func makeUIGestureRecognizer(context: Context) -> TouchWatcher {
        let watcher = TouchWatcher()
        watcher.cancelsTouchesInView = false
        watcher.delaysTouchesEnded = false
        watcher.delegate = context.coordinator
        return watcher
    }

    func updateUIGestureRecognizer(_ watcher: TouchWatcher, context: Context) {
        let converter = context.converter
        let touched = touched
        watcher.touched = { began in touched(began ? converter.localLocation : nil) }
    }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        func gestureRecognizer(
            _ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer
        ) -> Bool { true }
    }
}

/// Never recognizes anything: it only watches.
final class TouchWatcher: UIGestureRecognizer {
    var touched: (_ began: Bool) -> Void = { _ in }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        touched(numberOfTouches == 1)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
        state = .failed
    }

    /// The thread scrolls, or the system took the touch.
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) {
        touched(false)
        state = .failed
    }
}
