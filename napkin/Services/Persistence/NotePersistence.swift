import Foundation

enum NotePersistence {
    static var directoryURL: URL = {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let dir = base.appendingPathComponent("Shredder", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }()

    static var noteURL: URL { directoryURL.appendingPathComponent("ephemeral_note.txt") }

    static func load() -> String {
        guard let data = try? Data(contentsOf: noteURL), let str = String(data: data, encoding: .utf8) else {
            return ""
        }
        return str
    }

    static func save(_ text: String) {
        guard let data = text.data(using: .utf8) else { return }
        try? data.write(to: noteURL, options: .atomic)
    }

    static func secureEraseIfExists() {
        guard FileManager.default.fileExists(atPath: noteURL.path) else { return }
        do {
            let attributes = try FileManager.default.attributesOfItem(atPath: noteURL.path)
            let fileSize = (attributes[.size] as? NSNumber)?.intValue ?? 0
            try overwrite(fileURL: noteURL, size: fileSize, pattern: 0x00)
            try overwrite(fileURL: noteURL, size: fileSize, pattern: 0xFF)
            try FileManager.default.removeItem(at: noteURL)
        } catch {
            // Fallback: try to delete even if overwrite fails
            try? FileManager.default.removeItem(at: noteURL)
        }
    }

    private static func overwrite(fileURL: URL, size: Int, pattern: UInt8) throws {
        guard size > 0 else { return }
        var buffer = Data(repeating: pattern, count: size)
        try buffer.write(to: fileURL, options: .atomic)
    }
} 
