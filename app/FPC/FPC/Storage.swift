import Foundation

enum StorageError: Error {
    case bundleTemplateNotFound
    case failedToCreateDirectory
    case failedToWriteFile
}

class Storage {
    private let fileManager = FileManager.default
    private let profilesFileName = "profiles.json"
    private let backupFileName = "profiles.json.bak"
    
    private var applicationSupportURL: URL {
        let urls = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask)
        let appSupportURL = urls.first!.appendingPathComponent("FPC")
        
        // Ensure directory exists
        try? fileManager.createDirectory(at: appSupportURL, withIntermediateDirectories: true, attributes: nil)
        
        return appSupportURL
    }
    
    private var profilesFileURL: URL {
        applicationSupportURL.appendingPathComponent(profilesFileName)
    }
    
    private var backupFileURL: URL {
        applicationSupportURL.appendingPathComponent(backupFileName)
    }
    
    init() {
        // Ensure directory exists and seed from default template if needed
        ensureDirectoryAndSeed()
    }
    
    private func ensureDirectoryAndSeed() {
        do {
            // Ensure application support directory exists
            try fileManager.createDirectory(at: applicationSupportURL, withIntermediateDirectories: true, attributes: nil)
            
            // Seed from bundled template if profiles don't exist
            if !fileManager.fileExists(atPath: profilesFileURL.path) {
                try seedFromBundledTemplate()
            }
        } catch {
            print("Failed to ensure directory and seed: \(error)")
        }
    }
    
    private func seedFromBundledTemplate() throws {
        guard let bundleURL = Bundle.main.url(forResource: "default", withExtension: "json", subdirectory: "Resources/Templates") else {
            throw StorageError.bundleTemplateNotFound
        }
        
        try loadOrSeed(bundleTemplateURL: bundleURL, profilesURL: profilesFileURL)
    }
    
    private func loadOrSeed(bundleTemplateURL: URL, profilesURL: URL) throws {
        let fm = FileManager.default
        if !fm.fileExists(atPath: profilesURL.path) {
            try fm.createDirectory(at: profilesURL.deletingLastPathComponent(), withIntermediateDirectories: true, attributes: nil)
            let tmp = profilesURL.appendingPathExtension("tmp")
            try Data(contentsOf: bundleTemplateURL).write(to: tmp, options: .atomic)
            // Atomic replace with backup
            _ = try? fm.replaceItem(at: profilesURL, withItemAt: tmp, backupItemName: "profiles.bak", options: .usingNewMetadataOnly, resultingItemURL: nil)
        }
    }
    
    func loadProfiles() -> [String: ChecklistProfile]? {
        guard fileManager.fileExists(atPath: profilesFileURL.path) else {
            return nil
        }
        
        do {
            let data = try Data(contentsOf: profilesFileURL)
            let template = try JSONDecoder().decode(ChecklistTemplate.self, from: data)
            return template.profiles
        } catch {
            print("Failed to load profiles: \(error)")
            
            // Try to load from backup
            if fileManager.fileExists(atPath: backupFileURL.path) {
                do {
                    let data = try Data(contentsOf: backupFileURL)
                    let template = try JSONDecoder().decode(ChecklistTemplate.self, from: data)
                    return template.profiles
                } catch {
                    print("Failed to load from backup: \(error)")
                }
            }
            
            return nil
        }
    }
    
    func saveProfiles(_ profiles: [String: ChecklistProfile]) {
        let template = ChecklistTemplate(profiles: profiles)
        
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = .prettyPrinted
            let data = try encoder.encode(template)
            
            try writeAtomically(data, to: profilesFileURL)
            
        } catch {
            print("Failed to save profiles: \(error)")
            
            // Try to restore from backup on failure
            if fileManager.fileExists(atPath: backupFileURL.path) {
                try? fileManager.copyItem(at: backupFileURL, to: profilesFileURL)
            }
        }
    }
    
    private func writeAtomically(_ data: Data, to url: URL) throws {
        let tmp = url.appendingPathExtension("tmp")
        try data.write(to: tmp, options: .atomic)
        try fileManager.replaceItem(at: url, withItemAt: tmp, backupItemName: "profiles.bak", options: .usingNewMetadataOnly, resultingItemURL: nil)
    }
    
    func exportProfiles() -> Data? {
        guard let profiles = loadProfiles() else { return nil }
        
        let template = ChecklistTemplate(profiles: profiles)
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        
        return try? encoder.encode(template)
    }
    
    func importProfiles(from data: Data) -> Bool {
        do {
            let template = try JSONDecoder().decode(ChecklistTemplate.self, from: data)
            saveProfiles(template.profiles)
            return true
        } catch {
            print("Failed to import profiles: \(error)")
            return false
        }
    }
}
