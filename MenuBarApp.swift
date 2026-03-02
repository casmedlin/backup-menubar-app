import SwiftUI
import AppKit

@main
struct BackupApp: App {
    @State private var sourcePath: String = UserDefaults.standard.string(forKey: "sourcePath") ?? "Not selected"
    @State private var destPath: String = UserDefaults.standard.string(forKey: "destPath") ?? "Not selected"
    @State private var lastBackup: Date? = nil
    
    let timer = Timer.publish(every: 3600 * 24, on: .main, in: .common).autoconnect()
    
    var body: some Scene {
        MenuBarExtra("Backup App", systemImage: "arrow.clockwise.icloud") {
            VStack {
                Text("Backup Utility").font(.headline)
                
                Divider()
                
                Text("Source:").font(.caption).foregroundColor(.secondary)
                Text(sourcePath).font(.system(size: 11)).lineLimit(1).truncationMode(.middle)
                Button("Select Source...") {
                    selectFolder { path in
                        sourcePath = path
                        UserDefaults.standard.set(path, forKey: "sourcePath")
                    }
                }
                
                Divider()
                
                Text("Destination:").font(.caption).foregroundColor(.secondary)
                Text(destPath).font(.system(size: 11)).lineLimit(1).truncationMode(.middle)
                Button("Select Destination...") {
                    selectFolder { path in
                        destPath = path
                        UserDefaults.standard.set(path, forKey: "destPath")
                    }
                }
                
                Divider()
                
                if let last = lastBackup {
                    Text("Last backup: \(last.formatted())").font(.caption2)
                }
                
                Button("Backup Now") {
                    triggerBackup()
                }
                .disabled(sourcePath == "Not selected" || destPath == "Not selected")
                
                Divider()
                
                Button("Quit") {
                    NSApplication.shared.terminate(nil)
                }
            }
            .onReceive(timer) { _ in
                triggerBackup()
            }
        }
        .menuBarExtraStyle(.window)
    }
    
    private func selectFolder(completion: @escaping (String) -> Void) {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        
        if panel.runModal() == .OK {
            if let url = panel.url {
                completion(url.path)
            }
        }
    }
    
    private func triggerBackup() {
        guard sourcePath != "Not selected", destPath != "Not selected" else { return }
        
        let sourceURL = URL(fileURLWithPath: sourcePath)
        let destURL = URL(fileURLWithPath: destPath)
        
        do {
            try BackupManager.shared.performBackup(source: sourceURL, destination: destURL)
            lastBackup = Date()
        } catch {
            print("Backup failed: \(error)")
        }
    }
}
