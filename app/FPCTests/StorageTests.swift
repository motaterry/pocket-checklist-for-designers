import XCTest
@testable import FPC

final class StorageTests: XCTestCase {
    var storage: Storage!
    var tempDirectory: URL!
    
    override func setUp() {
        super.setUp()
        storage = Storage()
        
        // Create a temporary directory for testing
        tempDirectory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try? FileManager.default.createDirectory(at: tempDirectory, withIntermediateDirectories: true)
    }
    
    override func tearDown() {
        // Clean up temporary directory
        try? FileManager.default.removeItem(at: tempDirectory)
        storage = nil
        super.tearDown()
    }
    
    func testLoadProfilesWhenFileDoesNotExist() {
        // This should return nil when no profiles file exists
        let profiles = storage.loadProfiles()
        XCTAssertNil(profiles)
    }
    
    func testSaveAndLoadProfiles() {
        let testProfiles: [String: ChecklistProfile] = [
            "test_profile": ChecklistProfile(
                name: "Test Profile",
                keywords: ["test", "keyword"],
                items: [
                    ChecklistItem(label: "Test item 1"),
                    ChecklistItem(label: "Test item 2", requires: ["test"])
                ]
            )
        ]
        
        // Save profiles
        storage.saveProfiles(testProfiles)
        
        // Load profiles
        let loadedProfiles = storage.loadProfiles()
        
        XCTAssertNotNil(loadedProfiles)
        XCTAssertEqual(loadedProfiles?.count, 1)
        XCTAssertEqual(loadedProfiles?["test_profile"]?.name, "Test Profile")
        XCTAssertEqual(loadedProfiles?["test_profile"]?.items.count, 2)
    }
    
    func testExportProfiles() {
        let testProfiles: [String: ChecklistProfile] = [
            "export_test": ChecklistProfile(
                name: "Export Test",
                keywords: ["export"],
                items: [ChecklistItem(label: "Export item")]
            )
        ]
        
        storage.saveProfiles(testProfiles)
        
        let exportData = storage.exportProfiles()
        XCTAssertNotNil(exportData)
        
        // Verify the exported data can be decoded
        let template = try? JSONDecoder().decode(ChecklistTemplate.self, from: exportData!)
        XCTAssertNotNil(template)
        XCTAssertEqual(template?.profiles.count, 1)
    }
    
    func testImportProfiles() {
        let testTemplate = ChecklistTemplate(
            profiles: [
                "import_test": ChecklistProfile(
                    name: "Import Test",
                    keywords: ["import"],
                    items: [ChecklistItem(label: "Import item")]
                )
            ]
        )
        
        let templateData = try! JSONEncoder().encode(testTemplate)
        let success = storage.importProfiles(from: templateData)
        
        XCTAssertTrue(success)
        
        let loadedProfiles = storage.loadProfiles()
        XCTAssertNotNil(loadedProfiles)
        XCTAssertEqual(loadedProfiles?["import_test"]?.name, "Import Test")
    }
    
    func testImportInvalidData() {
        let invalidData = "invalid json data".data(using: .utf8)!
        let success = storage.importProfiles(from: invalidData)
        
        XCTAssertFalse(success)
    }
}
