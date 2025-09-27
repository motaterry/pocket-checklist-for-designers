import AppKit
import SwiftUI

class MenuBarController: NSObject {
    private var statusItem: NSStatusItem?
    private var floatingPanel: FloatingPanel?
    private let checklistModel = ChecklistModel()
    private let hotkeyBinding = HotkeyBinding()
    
    override init() {
        super.init()
        setupStatusItem()
        setupFloatingPanel()
        setupHotkeys()
    }
    
    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        guard let statusItem = statusItem else { return }
        
        // Set icon or title
        if let button = statusItem.button {
            button.title = "FPC"
            button.font = NSFont.systemFont(ofSize: 14, weight: .medium)
        }
        
        // Create and set menu
        let menu = createMenu()
        statusItem.menu = menu
    }
    
    private func createMenu() -> NSMenu {
        let menu = NSMenu()
        
        // Toggle Checklist
        let toggleItem = NSMenuItem(
            title: "Toggle Checklist (⌥⌘K)",
            action: #selector(togglePanel),
            keyEquivalent: ""
        )
        toggleItem.target = self
        menu.addItem(toggleItem)
        
        menu.addItem(NSMenuItem.separator())
        
        // Clear checks
        let clearItem = NSMenuItem(
            title: "Clear Checks",
            action: #selector(clearChecks),
            keyEquivalent: ""
        )
        clearItem.target = self
        menu.addItem(clearItem)
        
        // Open Templates
        let templatesItem = NSMenuItem(
            title: "Open Templates…",
            action: #selector(openTemplates),
            keyEquivalent: ""
        )
        templatesItem.target = self
        menu.addItem(templatesItem)
        
        menu.addItem(NSMenuItem.separator())
        
        // Quit
        let quitItem = NSMenuItem(
            title: "Quit",
            action: #selector(quitApp),
            keyEquivalent: "q"
        )
        quitItem.target = self
        menu.addItem(quitItem)
        
        return menu
    }
    
    private func setupFloatingPanel() {
        floatingPanel = FloatingPanel(checklistModel: checklistModel)
    }
    
    private func setupHotkeys() {
        hotkeyBinding.setMenuBarController(self)
    }
    
    @objc func togglePanel() {
        floatingPanel?.toggle()
    }
    
    @objc private func clearChecks() {
        checklistModel.clearAllChecks()
    }
    
    @objc private func openTemplates() {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let dir = base.appendingPathComponent("FPC", isDirectory: true)
        
        do {
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true, attributes: nil)
            NSWorkspace.shared.open(dir)
        } catch {
            print("Failed to create or open templates directory: \(error)")
        }
    }
    
    @objc private func quitApp() {
        NSApplication.shared.terminate(nil)
    }
    
    // Public method for AppDelegate
    func showPanel() {
        floatingPanel?.show()
    }
}
