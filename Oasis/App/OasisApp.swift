import SwiftUI
import AppKit

@main
struct OasisApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        ProcessInfo.processInfo.automaticTerminationSupportEnabled = false
        NSApp.setActivationPolicy(.accessory)

        // Initialize status bar controller (holds reference to itself via singleton)
        _ = StatusBarController.shared
    }

    func applicationWillTerminate(_ notification: Notification) {
        FitnessStore.shared.save()
    }

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        return .terminateNow
    }
}
