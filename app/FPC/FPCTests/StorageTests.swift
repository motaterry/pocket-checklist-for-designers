import XCTest
@testable import FPC

final class StorageTests: XCTestCase {
    var storage: Storage!
    var tempDirectoryURL: URL!
    
    override func setUp() {
        super.setUp()
        
        // Create a temporary directory for testing
        let tempDir = NSTemporaryDirectory()
        tempDirectoryURL = URL(fileURLWithPath: tempDir).appendingPathComponent("FPCTests-\(UUID().uuidString)")
        
        try? FileManager.default.createDirectory(at: tempDirectoryURL, withIntermediateDirectories: true, attributes: nil)
        
        storage = Storage()
    }
    
    override func tearDown() {
        // Clean up temporary directory
        try? FileManager.default.removeItem(at: tempDirectoryURL)
        
        storage = nil
        super.tearDown()
    }
    
    func testSaveAndLoadProfiles() {
        let testProfiles: [String: ChecklistProfile] = [
            "test_profile": ChecklistProfile(
                name: "Test Profile",
                keywords: ["test", "keyword"],
                items: [
                    ChecklistItem(label: "Test item 1", checked: false, requires: []),
                    ChecklistItem(label: "Test item 2", checked: true, requires: ["test"])
                ]
            ),
            "another_profile": ChecklistProfile(
                name: "Another Profile",
                keywords: ["another", "test"],
                items: [
                    ChecklistItem(label: "Another item", checked: false, requires: ["another"])
                ]
            )
        ]
        
        // Save profiles
        storage.saveProfiles(testProfiles)
        
        // Load profiles
        let loadedProfiles = storage.loadProfiles()
        
        XCTAssertNotNil(loadedProfiles, "Should be able to load saved profiles")
        XCTAssertEqual(loadedProfiles?.count, 2, "Should load correct number of profiles")
        
        // Check first profile
        let testProfile = loadedProfiles?["test_profile"]
        XCTAssertNotNil(testProfile, "Should load test profile")
        XCTAssertEqual(testProfile?.name, "Test Profile", "Should have correct profile name")
        XCTAssertEqual(testProfile?.keywords, ["test", "keyword"], "Should have correct keywords")
        XCTAssertEqual(testProfile?.items.count, 2, "Should have correct number of items")
        
        // Check first item
        let firstItem = testProfile?.items.first
        XCTAssertEqual(firstItem?.label, "Test item 1", "Should have correct item label")
        XCTAssertFalse(firstItem?.checked ?? true, "Should have correct checked state")
        XCTAssertEqual(firstItem?.requires, [], "Should have correct requires array")
        
        // Check second item
        let secondItem = testProfile?.items.last
        XCTAssertEqual(secondItem?.label, "Test item 2", "Should have correct item label")
        XCTAssertTrue(secondItem?.checked ?? false, "Should have correct checked state")
        XCTAssertEqual(secondItem?.requires, ["test"], "Should have correct requires array")
    }
    
    func testLoadNonexistentProfiles() {
        // Create a new storage instance that won't have any saved data
        let freshStorage = Storage()
        
        // The storage should load default profiles from the bundle
        let profiles = freshStorage.loadProfiles()
        
        // Should have default profiles
        XCTAssertNotNil(profiles, "Should load default profiles when none exist")
        XCTAssertTrue(profiles?.keys.contains("new_feature") ?? false, "Should have new_feature profile")
        XCTAssertTrue(profiles?.keys.contains("existing_feature") ?? false, "Should have existing_feature profile")
        XCTAssertTrue(profiles?.keys.contains("handoff") ?? false, "Should have handoff profile")
    }
    
    func testExportProfiles() {
        let testProfiles: [String: ChecklistProfile] = [
            "export_test": ChecklistProfile(
                name: "Export Test",
                keywords: ["export"],
                items: [
                    ChecklistItem(label: "Export item", checked: false, requires: ["export"])
                ]
            )
        ]
        
        storage.saveProfiles(testProfiles)
        
        let exportData = storage.exportProfiles()
        XCTAssertNotNil(exportData, "Should be able to export profiles")
        
        // Verify the exported data can be decoded
        guard let data = exportData else {
            XCTFail("Export data should not be nil")
            return
        }
        
        let decoder = JSONDecoder()
        let template = try? decoder.decode(ChecklistTemplate.self, from: data)
        
        XCTAssertNotNil(template, "Exported data should be valid JSON")
        XCTAssertEqual(template?.profiles.count, 1, "Should export correct number of profiles")
        XCTAssertEqual(template?.profiles["export_test"]?.name, "Export Test", "Should export correct profile data")
    }
    
    func testImportProfiles() {
        let testTemplate = ChecklistTemplate(
            version: 1,
            profiles: [
                "import_test": ChecklistProfile(
                    name: "Import Test",
                    keywords: ["import"],
                    items: [
                        ChecklistItem(label: "Import item", checked: true, requires: ["import"])
                    ]
                )
            ]
        )
        
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        
        guard let templateData = try? encoder.encode(testTemplate) else {
            XCTFail("Should be able to encode test template")
            return
        }
        
        let success = storage.importProfiles(from: templateData)
        XCTAssertTrue(success, "Should successfully import valid profiles")
        
        // Verify imported data
        let loadedProfiles = storage.loadProfiles()
        XCTAssertNotNil(loadedProfiles, "Should be able to load imported profiles")
        XCTAssertEqual(loadedProfiles?["import_test"]?.name, "Import Test", "Should import correct profile data")
        XCTAssertEqual(loadedProfiles?["import_test"]?.items.first?.checked, true, "Should import correct item state")
    }
    
    func testImportInvalidData() {
        let invalidData = "{ invalid json }".data(using: .utf8)!
        let success = storage.importProfiles(from: invalidData)
        
        XCTAssertFalse(success, "Should fail to import invalid JSON")
    }
    
    func testRoundTripConsistency() {
        let originalProfiles: [String: ChecklistProfile] = [
            "roundtrip_test": ChecklistProfile(
                name: "Round Trip Test",
                keywords: ["roundtrip", "test", "consistency"],
                items: [
                    ChecklistItem(label: "First item", checked: false, requires: ["roundtrip"]),
                    ChecklistItem(label: "Second item", checked: true, requires: ["test", "consistency"]),
                    ChecklistItem(label: "Third item", checked: false, requires: [])
                ]
            )
        ]
        
        // Save -> Load -> Export -> Import -> Load
        storage.saveProfiles(originalProfiles)
        
        let firstLoad = storage.loadProfiles()
        XCTAssertNotNil(firstLoad, "First load should succeed")
        
        let exportData = storage.exportProfiles()
        XCTAssertNotNil(exportData, "Export should succeed")
        
        let importSuccess = storage.importProfiles(from: exportData!)
        XCTAssertTrue(importSuccess, "Import should succeed")
        
        let finalLoad = storage.loadProfiles()
        XCTAssertNotNil(finalLoad, "Final load should succeed")
        
        // Compare original and final
        let originalProfile = originalProfiles["roundtrip_test"]
        let finalProfile = finalLoad?["roundtrip_test"]
        
        XCTAssertEqual(originalProfile?.name, finalProfile?.name, "Profile name should be consistent")
        XCTAssertEqual(originalProfile?.keywords, finalProfile?.keywords, "Keywords should be consistent")
        XCTAssertEqual(originalProfile?.items.count, finalProfile?.items.count, "Item count should be consistent")
        
        // Check each item
        for (index, originalItem) in (originalProfile?.items ?? []).enumerated() {
            let finalItem = finalProfile?.items[index]
            XCTAssertEqual(originalItem.label, finalItem?.label, "Item \(index) label should be consistent")
            XCTAssertEqual(originalItem.checked, finalItem?.checked, "Item \(index) checked state should be consistent")
            XCTAssertEqual(originalItem.requires, finalItem?.requires, "Item \(index) requires should be consistent")
        }
    }
}
