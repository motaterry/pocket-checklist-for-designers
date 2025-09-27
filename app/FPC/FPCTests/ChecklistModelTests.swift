import XCTest
@testable import FPC

final class ChecklistModelTests: XCTestCase {
    var model: ChecklistModel!
    
    override func setUp() {
        super.setUp()
        model = ChecklistModel()
        
        // Wait for initial loading to complete
        let expectation = XCTestExpectation(description: "Model loaded")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            expectation.fulfill()
        }
        wait(for: [expectation], timeout: 1.0)
    }
    
    override func tearDown() {
        model = nil
        super.tearDown()
    }
    
    func testInitialState() {
        XCTAssertFalse(model.isLoading, "Model should not be loading after initialization")
        XCTAssertFalse(model.profiles.isEmpty, "Profiles should be loaded")
        XCTAssertTrue(model.availableProfiles.contains("new_feature"), "Should have new_feature profile")
        XCTAssertTrue(model.availableProfiles.contains("existing_feature"), "Should have existing_feature profile")
        XCTAssertTrue(model.availableProfiles.contains("handoff"), "Should have handoff profile")
    }
    
    func testProfileSwitching() {
        let originalProfile = model.currentProfile
        let availableProfiles = model.availableProfiles
        
        guard availableProfiles.count > 1,
              let newProfile = availableProfiles.first(where: { $0 != originalProfile }) else {
            XCTFail("Need at least 2 profiles for this test")
            return
        }
        
        model.setCurrentProfile(newProfile)
        XCTAssertEqual(model.currentProfile, newProfile, "Current profile should change")
        
        // Test invalid profile
        model.setCurrentProfile("nonexistent_profile")
        XCTAssertEqual(model.currentProfile, newProfile, "Current profile should not change for invalid profile")
    }
    
    func testAddItem() {
        let initialCount = model.currentProfileItems.count
        let newItem = ChecklistItem(label: "Test item")
        
        model.addItem(newItem)
        
        XCTAssertEqual(model.currentProfileItems.count, initialCount + 1, "Item count should increase")
        XCTAssertEqual(model.currentProfileItems.last?.label, "Test item", "Last item should be the added item")
        XCTAssertFalse(model.currentProfileItems.last?.checked ?? true, "New item should be unchecked")
    }
    
    func testToggleItem() {
        guard !model.currentProfileItems.isEmpty else {
            XCTFail("Need at least one item for this test")
            return
        }
        
        let initialChecked = model.currentProfileItems[0].checked
        
        model.toggleItem(at: 0)
        
        XCTAssertNotEqual(model.currentProfileItems[0].checked, initialChecked, "Item checked state should toggle")
        
        // Test invalid index
        let itemCount = model.currentProfileItems.count
        model.toggleItem(at: itemCount + 10) // Should not crash
    }
    
    func testRemoveItem() {
        // Add an item first
        let testItem = ChecklistItem(label: "Item to remove")
        model.addItem(testItem)
        
        let initialCount = model.currentProfileItems.count
        guard initialCount > 0 else {
            XCTFail("Need at least one item for this test")
            return
        }
        
        model.removeItem(at: initialCount - 1) // Remove the last item
        
        XCTAssertEqual(model.currentProfileItems.count, initialCount - 1, "Item count should decrease")
        
        // Test invalid index
        model.removeItem(at: 999) // Should not crash
    }
    
    func testUpdateItemLabel() {
        guard !model.currentProfileItems.isEmpty else {
            XCTFail("Need at least one item for this test")
            return
        }
        
        let newLabel = "Updated test label"
        model.updateItemLabel(at: 0, newLabel: newLabel)
        
        XCTAssertEqual(model.currentProfileItems[0].label, newLabel, "Item label should be updated")
        
        // Test invalid index
        model.updateItemLabel(at: 999, newLabel: "Should not crash") // Should not crash
    }
    
    func testClearAllChecks() {
        // First, check some items
        for i in 0..<min(3, model.currentProfileItems.count) {
            if !model.currentProfileItems[i].checked {
                model.toggleItem(at: i)
            }
        }
        
        // Verify some items are checked
        let checkedCount = model.currentProfileItems.filter { $0.checked }.count
        if checkedCount == 0 {
            // Add and check an item if none are checked
            let testItem = ChecklistItem(label: "Test item")
            model.addItem(testItem)
            model.toggleItem(at: model.currentProfileItems.count - 1)
        }
        
        let finalCheckedCount = model.currentProfileItems.filter { $0.checked }.count
        XCTAssertGreaterThan(finalCheckedCount, 0, "Should have some checked items before clearing")
        
        // Clear all checks
        model.clearAllChecks()
        
        // Verify no items are checked
        let remainingCheckedCount = model.currentProfileItems.filter { $0.checked }.count
        XCTAssertEqual(remainingCheckedCount, 0, "All items should be unchecked after clearing")
    }
    
    func testProfileDisplayNames() {
        let displayNames = model.profileDisplayNames
        
        XCTAssertEqual(displayNames["new_feature"], "New Feature", "Should have correct display name")
        XCTAssertEqual(displayNames["existing_feature"], "Existing Feature", "Should have correct display name")
        XCTAssertEqual(displayNames["handoff"], "Handoff", "Should have correct display name")
    }
    
    func testMoveItem() {
        // Add some test items
        model.addItem(ChecklistItem(label: "Item 1"))
        model.addItem(ChecklistItem(label: "Item 2"))
        model.addItem(ChecklistItem(label: "Item 3"))
        
        let itemCount = model.currentProfileItems.count
        guard itemCount >= 3 else {
            XCTFail("Need at least 3 items for move test")
            return
        }
        
        let firstItemLabel = model.currentProfileItems[0].label
        let secondItemLabel = model.currentProfileItems[1].label
        
        // Move first item to position 2 (after second item)
        model.moveItem(from: IndexSet([0]), to: 2)
        
        // Verify the move
        XCTAssertEqual(model.currentProfileItems[0].label, secondItemLabel, "Second item should now be first")
        XCTAssertEqual(model.currentProfileItems[1].label, firstItemLabel, "First item should now be second")
    }
}
