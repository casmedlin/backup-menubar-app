import Foundation

class BackupManager {
    static let shared = BackupManager()
    
    private let fileManager = FileManager.default
    
    func performBackup(source: URL, destination: URL) throws {
        let dateString = ISO8601DateFormatter().string(from: Date()).replacingOccurrences(of: ":", with: "-")
        let backupFolder = destination.appendingPathComponent("Backup_\(dateString)")
        
        // Create the backup folder
        try fileManager.createDirectory(at: backupFolder, withIntermediateDirectories: true)
        
        // Copy contents
        let contents = try fileManager.contentsOfDirectory(at: source, includingPropertiesForKeys: nil)
        for item in contents {
            let target = backupFolder.appendingPathComponent(item.lastPathComponent)
            try fileManager.copyItem(at: item, to: target)
        }
        
        print("Backup completed to: \(backupFolder.path)")
        try cleanupOldBackups(at: destination)
    }
    
    func cleanupOldBackups(at destination: URL) throws {
        let contents = try fileManager.contentsOfDirectory(at: destination, includingPropertiesForKeys: [URLResourceKey.creationDateKey], options: .skipsHiddenFiles)
        
        let now = Date()
        let threeDaysAgo = Calendar.current.date(byAdding: .day, value: -3, to: now)!
        
        for folder in contents {
            if folder.lastPathComponent.hasPrefix("Backup_") {
                let resourceValues = try folder.resourceValues(forKeys: [URLResourceKey.creationDateKey])
                if let creationDate = resourceValues.creationDate, creationDate < threeDaysAgo {
                    print("Deleting old backup: \(folder.path)")
                    try fileManager.removeItem(at: folder)
                }
            }
        }
    }
}
