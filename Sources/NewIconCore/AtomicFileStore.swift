import Foundation

public enum AtomicFileStore {
    private static let maxLogBytes: UInt64 = 10 * 1024 * 1024

    public static func readJSON<T: Decodable>(_ type: T.Type, from url: URL) throws -> T {
        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode(type, from: data)
    }

    public static func writeJSON<T: Encodable>(_ value: T, to url: URL) throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        let data = try encoder.encode(value)
        try writeDataAtomically(data, to: url)
    }

    public static func writeDataAtomically(_ data: Data, to url: URL) throws {
        let fm = FileManager.default
        let dir = url.deletingLastPathComponent()
        try fm.createDirectory(at: dir, withIntermediateDirectories: true)
        let tmpURL = dir.appendingPathComponent(".\(url.lastPathComponent).\(UUID().uuidString).tmp")
        try data.write(to: tmpURL, options: [.atomic])
        if fm.fileExists(atPath: url.path) {
            _ = try fm.replaceItemAt(url, withItemAt: tmpURL)
        } else {
            try fm.moveItem(at: tmpURL, to: url)
        }
    }

    public static func appendEvent(_ entry: EventLogEntry, to url: URL, archiveURL: URL) throws {
        let fm = FileManager.default
        let dir = url.deletingLastPathComponent()
        try fm.createDirectory(at: dir, withIntermediateDirectories: true)
        if let attrs = try? fm.attributesOfItem(atPath: url.path),
           let size = attrs[.size] as? UInt64,
           size >= maxLogBytes {
            try? fm.removeItem(at: archiveURL)
            try? fm.moveItem(at: url, to: archiveURL)
        }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        var line = try encoder.encode(entry)
        line.append(0x0A)
        if fm.fileExists(atPath: url.path) {
            let handle = try FileHandle(forWritingTo: url)
            defer { try? handle.close() }
            try handle.seekToEnd()
            try handle.write(contentsOf: line)
        } else {
            try line.write(to: url, options: [.atomic])
        }
    }

    public static func readEvents(from url: URL, limit: Int = 300) -> [EventLogEntry] {
        guard let text = try? String(contentsOf: url, encoding: .utf8) else {
            return []
        }
        let decoder = JSONDecoder()
        let lines = text.split(whereSeparator: \.isNewline)
        var result: [EventLogEntry] = []
        result.reserveCapacity(min(lines.count, limit))
        for raw in lines.reversed() {
            if result.count >= limit { break }
            if let data = raw.data(using: .utf8),
               let entry = try? decoder.decode(EventLogEntry.self, from: data) {
                result.append(entry)
            }
        }
        return result
    }
}
