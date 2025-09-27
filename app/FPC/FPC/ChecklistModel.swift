import Foundation
import SwiftUI

struct ChecklistItem: Identifiable, Codable {
    let id: UUID
    var label: String
    var checked: Bool
    var requires: [String]
    
    init(label: String, checked: Bool = false, requires: [String] = []) {
        self.id = UUID()
        self.label = label
        self.checked = checked
        self.requires = requires
    }
}

struct ChecklistProfile: Codable {
    var name: String
    var keywords: [String]
    var items: [ChecklistItem]
    
    init(name: String, keywords: [String], items: [ChecklistItem]) {
        self.name = name
        self.keywords = keywords
        self.items = items
    }
}

struct ChecklistTemplate: Codable {
    var version: Int
    var profiles: [String: ChecklistProfile]
    
    init(version: Int = 1, profiles: [String: ChecklistProfile] = [:]) {
        self.version = version
        self.profiles = profiles
    }
}

class ChecklistModel: ObservableObject {
    @Published var currentProfile: String = "new_feature"
    @Published var profiles: [String: ChecklistProfile] = [:]
    @Published var isLoading = false
    
    private let storage = Storage()
    
    init() {
        loadProfiles()
    }
    
    var currentProfileItems: [ChecklistItem] {
        profiles[currentProfile]?.items ?? []
    }
    
    var availableProfiles: [String] {
        Array(profiles.keys).sorted()
    }
    
    var profileDisplayNames: [String: String] {
        var names: [String: String] = [:]
        for (key, profile) in profiles {
            names[key] = profile.name
        }
        return names
    }
    
    func loadProfiles() {
        isLoading = true
        
        if let loadedProfiles = storage.loadProfiles() {
            profiles = loadedProfiles
        } else {
            createDefaultProfiles()
            storage.saveProfiles(profiles)
        }
        
        // Ensure current profile exists
        if !profiles.keys.contains(currentProfile) {
            currentProfile = profiles.keys.first ?? "new_feature"
        }
        
        isLoading = false
    }
    
    private func createDefaultProfiles() {
        profiles = [
            "new_feature": ChecklistProfile(
                name: "New Feature",
                keywords: ["tooltip", "empty state", "loading", "error", "aria", "tab order"],
                items: [
                    ChecklistItem(label: "states: empty, loading, error", requires: ["empty state", "loading", "error"]),
                    ChecklistItem(label: "tooltip / inline help", requires: ["tooltip"]),
                    ChecklistItem(label: "focus order + keyboard paths", requires: ["tab order", "aria"])
                ]
            ),
            "existing_feature": ChecklistProfile(
                name: "Existing Feature",
                keywords: ["regression", "copy", "i18n", "overflow"],
                items: [
                    ChecklistItem(label: "check regressions in impacted views", requires: ["regression"]),
                    ChecklistItem(label: "i18n/overflow (truncation, long strings)", requires: ["i18n", "overflow"])
                ]
            ),
            "handoff": ChecklistProfile(
                name: "Handoff",
                keywords: ["empty state", "error state", "loading", "copy", "metrics"],
                items: [
                    ChecklistItem(label: "dev notes: states, copy, metrics, edge cases", requires: ["empty state", "error state", "loading", "copy", "metrics"]),
                    ChecklistItem(label: "assets exported + naming ok", requires: [])
                ]
            )
        ]
    }
    
    func setCurrentProfile(_ profile: String) {
        if profiles.keys.contains(profile) {
            currentProfile = profile
        }
    }
    
    func addItem(_ item: ChecklistItem) {
        profiles[currentProfile]?.items.append(item)
        saveProfiles()
    }
    
    func removeItem(at index: Int) {
        guard index < currentProfileItems.count else { return }
        profiles[currentProfile]?.items.remove(at: index)
        saveProfiles()
    }
    
    func toggleItem(at index: Int) {
        guard index < currentProfileItems.count else { return }
        profiles[currentProfile]?.items[index].checked.toggle()
        saveProfiles()
    }
    
    func updateItemLabel(at index: Int, newLabel: String) {
        guard index < currentProfileItems.count else { return }
        profiles[currentProfile]?.items[index].label = newLabel
        saveProfiles()
    }
    
    func moveItem(from source: IndexSet, to destination: Int) {
        profiles[currentProfile]?.items.move(fromOffsets: source, toOffset: destination)
        saveProfiles()
    }
    
    func clearAllChecks() {
        for profileName in profiles.keys {
            for i in 0..<(profiles[profileName]?.items.count ?? 0) {
                profiles[profileName]?.items[i].checked = false
            }
        }
        saveProfiles()
    }
    
    private func saveProfiles() {
        storage.saveProfiles(profiles)
    }
    
    func exportProfiles() -> Data? {
        return storage.exportProfiles()
    }
    
    func importProfiles(from data: Data) -> Bool {
        if storage.importProfiles(from: data) {
            loadProfiles()
            return true
        }
        return false
    }
}
