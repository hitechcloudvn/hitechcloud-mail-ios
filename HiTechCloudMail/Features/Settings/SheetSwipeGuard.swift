import SwiftUI
import UIKit

extension View {
    /// While `isOn`, swiping the sheet down or tapping outside it leaves it open and calls
    /// `asks` instead, to ask first about what would be lost.
    func asksBeforeSheetCloses(_ isOn: Bool, asks: @escaping () -> Void) -> some View {
        interactiveDismissDisabled(isOn)
            .background { SheetSwipeGuard(isOn: isOn, asks: asks) }
    }
}

/// SwiftUI can hold a sheet open but does not say that someone tried to close it: the
/// sheet's own delegate does. Everything else still goes to SwiftUI's.
private struct SheetSwipeGuard: UIViewControllerRepresentable {
    let isOn: Bool
    let asks: () -> Void

    func makeUIViewController(context: Context) -> Controller { Controller() }

    func updateUIViewController(_ controller: Controller, context: Context) {
        controller.relay.asks = asks
        controller.isOn = isOn
    }

    static func dismantleUIViewController(_ controller: Controller, coordinator: ()) {
        controller.isOn = false
    }

    final class Controller: UIViewController {
        let relay = Relay()
        var isOn = false {
            didSet { if isOn != oldValue { attach() } }
        }
        /// The sheet listened to, kept so it is given back when the page has left it.
        private weak var sheet: UIPresentationController?

        override func viewDidAppear(_ animated: Bool) {
            super.viewDidAppear(animated)
            attach()
        }

        private func attach() {
            if isOn {
                guard sheet == nil, let found = enclosingSheet, found.delegate !== relay else { return }
                relay.next = found.delegate
                found.delegate = relay
                sheet = found
            } else if let sheet {
                if sheet.delegate === relay { sheet.delegate = relay.next }
                self.sheet = nil
            }
        }

        private var enclosingSheet: UIPresentationController? {
            var top: UIViewController = self
            while let parent = top.parent { top = parent }
            return top.presentingViewController == nil ? nil : top.presentationController
        }
    }

    final class Relay: NSObject, UIAdaptivePresentationControllerDelegate {
        /// UIKit asks what a delegate answers to on the main thread, though it does not say so.
        nonisolated(unsafe) weak var next: UIAdaptivePresentationControllerDelegate?
        var asks: () -> Void = {}

        func presentationControllerDidAttemptToDismiss(_ presentationController: UIPresentationController) {
            asks()
        }

        nonisolated override func responds(to selector: Selector!) -> Bool {
            super.responds(to: selector) || next?.responds(to: selector) == true
        }

        nonisolated override func forwardingTarget(for selector: Selector!) -> Any? {
            next?.responds(to: selector) == true ? next : super.forwardingTarget(for: selector)
        }
    }
}
