import AppKit
import SwiftUI

/// Keeps the main window's minimum size in sync with the visible layout.
/// The empty state remains freely resizable; entering a selected task detail
/// restores the original two-column working size.
struct WindowSizeSync: NSViewRepresentable {
    let isEmpty: Bool
    let hasSelection: Bool

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeNSView(context: Context) -> WindowSizeProbe {
        let view = WindowSizeProbe()
        view.onWindowChange = { window in
            context.coordinator.window = window
            context.coordinator.apply(isEmpty: isEmpty, hasSelection: hasSelection, force: true)
        }
        return view
    }

    func updateNSView(_ nsView: WindowSizeProbe, context: Context) {
        context.coordinator.isEmpty = isEmpty
        context.coordinator.hasSelection = hasSelection
        context.coordinator.apply(isEmpty: isEmpty, hasSelection: hasSelection, force: false)
    }

    final class Coordinator {
        weak var window: NSWindow?
        var isEmpty: Bool?
        var hasSelection: Bool?

        func apply(isEmpty: Bool, hasSelection: Bool, force: Bool) {
            guard let window else { return }
            let minSize = isEmpty ? NSSize(width: 430, height: 360)
                                  : NSSize(width: 820, height: 520)
            window.minSize = minSize

            let enteredDetail = hasSelection && (force || self.hasSelection != true || self.isEmpty == true)
            if enteredDetail {
                let current = window.contentView?.bounds.size ?? window.contentLayoutRect.size
                window.setContentSize(NSSize(width: max(820, current.width),
                                             height: max(520, current.height)))
            }

            self.isEmpty = isEmpty
            self.hasSelection = hasSelection
        }
    }
}

final class WindowSizeProbe: NSView {
    var onWindowChange: ((NSWindow) -> Void)?

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if let window { onWindowChange?(window) }
    }
}
