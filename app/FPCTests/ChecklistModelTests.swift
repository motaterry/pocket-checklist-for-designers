import XCTest
@testable import FPC

final class ChecklistModelTests: XCTestCase {
    var model: ChecklistModel!
    
    override func setUp() {
        super.setUp()
        model = ChecklistModel()
    }
    
    override func tearDown() {
        model = nil
        super.tearDown()
    }
    
    func testInitialState() {
        XCTAssertFalse(model.isLoading)
        XCTAssertEqual(model.currentProfile, "new_feature")
        XCTAssertFalse(model.profiles.isEmpty)
    }
    
    func testAddItem() {
        let initialCount = model.currentProfileItems.count
        let newItem = ChecklistItem(label: "Test item")
        
        model.addItem(newItem)
        
        XCTAssertEqual(model.currentProfileItems.count, initialCount + 1)
        XCTAssertEqual(model.currentProfileItems.last?.label, "Test item")
    }
    
    func testToggleItem() {
        let initialChecked = model.currentProfileItems.first?.checked ?? false
        
        model.toggleItem(at: 0)
        
        XCTAssertNotEqual(model.currentProfileItems.first?.checked, initialChecked)
    }
    
    func testRemoveItem() {
        let initialCount = model.currentProfileItems.count
        guard initialCount > 0 else { return }
        
        model.removeItem(at: 0)
        
        XCTAssertEqual(model.currentProfileItems.count, initialCount - 1)
    }
    
    func testClearAllChecks() {
        // First, check some items
        for i in 0..<min(3, model.currentProfileItems.count) {
            model.toggleItem(at: i)
        }
        
        // Verify some items are checked
        let checkedCount = model.currentProfileItems.filter { $0.checked }.count
        XCTAssertGreaterThan(checkedCount, 0)
        
        // Clear all checks
        model.clearAllChecks()
        
        // Verify no items are checked
        let remainingCheckedCount = model.currentProfileItems.filter { $0.checked }.count
        XCTAssertEqual(remainingCheckedCount, 0)
    }
    
    func testProfileSwitching() {
        let originalProfile = model.currentProfile
        let availableProfiles = model.availableProfiles
        
        guard availableProfiles.count > 1 else { return }
        
        let newProfile = availableProfiles.first { $0 != originalProfile }!
        model.setCurrentProfile(newProfile)
        
        XCTAssertEqual(model.currentProfile, newProfile)
    }
    
    func testUpdateItemLabel() {
        guard !model.currentProfileItems.isEmpty else { return }
        
        let newLabel = "Updated item label"
        model.updateItemLabel(at: 0, newLabel: newLabel)
        
        XCTAssertEqual(model.currentProfileItems[0].label, newLabel)
    }
}
