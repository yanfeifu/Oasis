import AppKit
import SwiftUI

final class DetailWindowController: NSObject {
    private var window: NSWindow?

    func show() {
        if window == nil {
            let hosting = NSHostingController(rootView: DetailWindowView())
            let win = NSWindow(contentViewController: hosting)
            win.setContentSize(NSSize(width: 800, height: 600))
            win.title = "Oasis - 健身记录"
            win.styleMask = [.titled, .closable, .miniaturizable, .resizable]
            win.isReleasedWhenClosed = false
            self.window = win
        }
        window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}
