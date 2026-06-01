import AppKit
import SwiftUI

final class StatusBarController: NSObject, NSPopoverDelegate {
    static let shared = StatusBarController()

    private var statusItem: NSStatusItem!
    private var popover: NSPopover!
    private var detailWindowController: DetailWindowController?

    var isPopoverShown: Bool { popover?.isShown ?? false }

    override init() {
        super.init()
        setupStatusBar()
        setupPopover()
    }

    private func setupStatusBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem.button {
            button.image = NSImage(
                systemSymbolName: "figure.strengthtraining.traditional",
                accessibilityDescription: "Oasis"
            )
            button.action = #selector(togglePopover)
            button.target = self
        }
    }

    private func setupPopover() {
        popover = NSPopover()
        popover.contentSize = NSSize(width: 400, height: 520)
        popover.behavior = .transient
        popover.delegate = self
        let hostingController = NSHostingController(
            rootView: FitnessPopoverView()
        )
        hostingController.view.clipsToBounds = false
        popover.contentViewController = hostingController
    }

    @objc func togglePopover() {
        if popover.isShown {
            popover.close()
        } else {
            if let button = statusItem.button {
                popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
                popover.contentViewController?.view.window?.makeKey()
            }
        }
    }

    func openDetailWindow() {
        if detailWindowController == nil {
            detailWindowController = DetailWindowController()
        }
        detailWindowController?.show()
    }

    func popoverDidClose(_ notification: Notification) {
        // popover closed
    }
}
