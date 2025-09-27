import SwiftUI
import AppKit

@main
struct FPCApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    private var menuBarController: MenuBarController?
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        // Hide dock icon since this is a menubar-only app
        NSApp.setActivationPolicy(.accessory)
        
        // Create and retain the menu bar controller
        menuBarController = MenuBarController()
    }
    
    func applicationWillTerminate(_ notification: Notification) {
        // Clean up if needed
        menuBarController = nil
    }
    
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        // Show the floating panel when clicking dock icon (if it appears)
        menuBarController?.showPanel()
        return true
    }
}
