import AppKit
import SwiftUI

class FloatingPanel: NSPanel {
    private let checklistModel: ChecklistModel
    private let windowFrameStore = WindowFrameStore()
    
    init(checklistModel: ChecklistModel) {
        self.checklistModel = checklistModel
        
        // Default frame - will be restored from saved frame if available
        let defaultFrame = NSRect(x: 100, y: 100, width: 320, height: 480)
        
        super.init(
            contentRect: defaultFrame,
            styleMask: [.titled, .closable, .utilityWindow],
            backing: .buffered,
            defer: false
        )
        
        setupPanel()
        setupContent()
        restoreFrame()
    }
    
    private func setupPanel() {
        // Window appearance
        titleVisibility = .hidden
        titlebarAppearsTransparent = true
        
        // Floating behavior
        level = .floating
        collectionBehavior.insert(.canJoinAllSpaces)
        collectionBehavior.insert(.fullScreenAuxiliary)
        collectionBehavior.insert(.ignoresCycle)     // avoid Cmd+` cycle
        
        // Draggable and persistent
        isMovableByWindowBackground = true
        isReleasedWhenClosed = false
        isExcludedFromWindowsMenu = true
        becomesKeyOnlyIfNeeded = true
        
        // Hide from window menu and Cmd+Tab
        hidesOnDeactivate = false
        
        // Start hidden (window starts hidden by default)
    }
    
    private func setupContent() {
        let checklistView = ChecklistView(model: checklistModel)
        let hostingView = NSHostingView(rootView: checklistView)
        
        contentView = hostingView
    }
    
    private func restoreFrame() {
        let defaultFrame = NSRect(x: 100, y: 100, width: 320, height: 480)
        let restoredFrame = windowFrameStore.restoreFrame(default: defaultFrame)
        setFrame(restoredFrame, display: false)
    }
    
    override func setFrame(_ frameRect: NSRect, display flag: Bool) {
        super.setFrame(frameRect, display: flag)
        windowFrameStore.saveFrame(frameRect)
    }
    
    func show() {
        makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
    
    func hide() {
        orderOut(nil)
    }
    
    func toggle() {
        if isVisible {
            hide()
        } else {
            show()
        }
    }
    
    override func close() {
        // Don't actually close, just hide
        hide()
    }
}
