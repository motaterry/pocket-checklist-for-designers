import SwiftUI
import AppKit

struct RegionSelector: View {
    @Binding var selectedRegion: CGRect?
    @State private var isSelecting = false
    
    var body: some View {
        // This is a stub implementation - a no-op view for now
        // Phase 2 will implement the actual region selection overlay
        
        VStack {
            Text("Region Selection")
                .font(.headline)
                .padding()
            
            Text("OCR region selection will be implemented in Phase 2")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding()
            
            Button("Cancel") {
                selectedRegion = nil
            }
            .buttonStyle(.bordered)
        }
        .frame(width: 300, height: 200)
        .background(Color(NSColor.windowBackgroundColor))
        .cornerRadius(12)
        .shadow(radius: 8)
    }
}

// MARK: - Region Selection Window (Stub)

class RegionSelectorWindow: NSWindow {
    private let completion: (CGRect?) -> Void
    
    init(completion: @escaping (CGRect?) -> Void) {
        self.completion = completion
        
        let contentRect = NSRect(x: 0, y: 0, width: 300, height: 200)
        
        super.init(
            contentRect: contentRect,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        
        setupWindow()
    }
    
    private func setupWindow() {
        // Window properties
        level = .screenSaver
        backgroundColor = NSColor.clear
        isOpaque = false
        hasShadow = false
        
        // Center on screen
        center()
        
        // Set up content
        let regionSelector = RegionSelector(selectedRegion: .constant(nil))
        let hostingController = NSHostingController(rootView: regionSelector)
        contentViewController = hostingController
    }
    
    func showRegionSelector() {
        makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        
        // TODO: Phase 2 will implement actual region selection
        // For now, just close after a delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.completion(nil)
            self.close()
        }
    }
    
    override func close() {
        completion(nil)
        super.close()
    }
}

// MARK: - Region Selection Coordinator

class RegionSelectionCoordinator {
    private var selectorWindow: RegionSelectorWindow?
    
    func selectRegion(completion: @escaping (CGRect?) -> Void) {
        // Close any existing selector
        selectorWindow?.close()
        
        // Create new selector window
        selectorWindow = RegionSelectorWindow { [weak self] region in
            completion(region)
            self?.selectorWindow = nil
        }
        
        // Show the selector
        selectorWindow?.showRegionSelector()
    }
}
