import Foundation
import KeyboardShortcuts

extension KeyboardShortcuts.Name {
    static let togglePanel = Self("togglePanel", default: .init(.k, modifiers: [.option, .command]))
}

class HotkeyBinding: ObservableObject {
    weak var menuBarController: MenuBarController?
    
    init() {
        setupHotkeys()
    }
    
    func setMenuBarController(_ controller: MenuBarController) {
        self.menuBarController = controller
    }
    
    private func setupHotkeys() {
        KeyboardShortcuts.onKeyUp(for: .togglePanel) { [weak self] in
            self?.togglePanel()
        }
    }
    
    private func togglePanel() {
        menuBarController?.togglePanel()
    }
}
