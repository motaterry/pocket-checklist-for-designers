import Foundation
import AppKit

class WindowFrameStore {
    private let frameKey = "FloatingPanelFrame"
    
    func saveFrame(_ frame: NSRect) {
        let frameString = NSStringFromRect(frame)
        UserDefaults.standard.set(frameString, forKey: frameKey)
    }
    
    func restoreFrame(default defaultFrame: NSRect) -> NSRect {
        guard let frameString = UserDefaults.standard.string(forKey: frameKey) else {
            return defaultFrame
        }
        
        let restoredFrame = NSRectFromString(frameString)
        
        // Validate that the frame is reasonable (not off-screen or too small)
        if restoredFrame.width < 200 || restoredFrame.height < 150 {
            return defaultFrame
        }
        
        // Check if frame is on screen
        let screens = NSScreen.screens
        let frameIntersectsScreen = screens.contains { screen in
            screen.frame.intersects(restoredFrame)
        }
        
        if !frameIntersectsScreen {
            return defaultFrame
        }
        
        return restoredFrame
    }
    
    func clearSavedFrame() {
        UserDefaults.standard.removeObject(forKey: frameKey)
    }
}
