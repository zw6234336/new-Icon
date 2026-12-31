import Foundation

public final class IconLibraryStore: @unchecked Sendable {
    public let paths: AppPaths
    private let lock = NSLock()
    private var cachedIndex: IconLibraryIndex

    public init(paths: AppPaths) {
        self.paths = paths
        try? paths.ensureDirectories()
        self.cachedIndex = (try? AtomicFileStore.readJSON(IconLibraryIndex.self, from: paths.iconLibraryIndexURL))
            ?? IconLibraryIndex()
        try? bootstrapBuiltins()
    }

    public func reload() {
        lock.lock()
        defer { lock.unlock() }
        self.cachedIndex = (try? AtomicFileStore.readJSON(IconLibraryIndex.self, from: paths.iconLibraryIndexURL))
            ?? IconLibraryIndex()
    }

    public func list() -> [IconLibraryItem] {
        lock.lock()
        defer { lock.unlock() }
        return cachedIndex.items
    }

    public func item(id: String) -> IconLibraryItem? {
        lock.lock()
        defer { lock.unlock() }
        return cachedIndex.items.first { $0.id == id }
    }

    public func item(forRef ref: String) -> IconLibraryItem? {
        guard let filename = Self.extractLibraryFilename(from: ref) else {
            return nil
        }
        lock.lock()
        defer { lock.unlock() }
        return cachedIndex.items.first { $0.filename == filename }
    }

    public func fileURL(for item: IconLibraryItem) -> URL {
        paths.iconLibraryDirectory.appendingPathComponent(item.filename)
    }

    public static func extractLibraryFilename(from ref: String) -> String? {
        if ref.hasPrefix("library://") {
            let raw = String(ref.dropFirst("library://".count))
            let clean = URL(fileURLWithPath: raw).lastPathComponent
            return clean.isEmpty ? nil : clean
        }
        if ref.hasPrefix("fallback://") {
            let raw = String(ref.dropFirst("fallback://".count))
            let clean = URL(fileURLWithPath: raw).lastPathComponent
            return clean.isEmpty ? nil : clean
        }
        return nil
    }

    public func resolveIconURL(ref: String) -> URL? {
        let trimmed = ref.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            return nil
        }
        if let filename = Self.extractLibraryFilename(from: trimmed) {
            return paths.iconLibraryDirectory.appendingPathComponent(filename)
        }
        let expanded = (trimmed as NSString).expandingTildeInPath
        return URL(fileURLWithPath: expanded)
    }

    public func bootstrapBuiltins() throws {
        try paths.ensureDirectories()
        lock.lock()
        defer { lock.unlock() }
        let fm = FileManager.default
        var changed = false
        let nowText = ISO8601DateFormatter().string(from: Date())

        for def in BuiltinIcons.allDefinitions {
            let destURL = paths.iconLibraryDirectory.appendingPathComponent(def.filename)
            let hasIndex = cachedIndex.items.contains { $0.id == def.id || $0.filename == def.filename }
            if hasIndex && fm.fileExists(atPath: destURL.path) {
                continue
            }
            if !fm.fileExists(atPath: destURL.path) {
                let data = BuiltinIcons.imageData(for: def, pixelSize: 512)
                try AtomicFileStore.writeDataAtomically(data, to: destURL)
            }
            if !hasIndex {
                let data = (try? Data(contentsOf: destURL)) ?? Data()
                let entry = IconLibraryItem(
                    id: def.id,
                    name: def.name,
                    filename: def.filename,
                    group: def.group,
                    format: "PNG",
                    sizeBytes: Int64(data.count),
                    sha256: IconConverter.sha256Hex(of: data),
                    isBuiltin: true,
                    importedAt: nowText
                )
                cachedIndex.items.append(entry)
                changed = true
            }
        }
        if changed || !fm.fileExists(atPath: paths.iconLibraryIndexURL.path) {
            try AtomicFileStore.writeJSON(cachedIndex, to: paths.iconLibraryIndexURL)
        }
    }

    @discardableResult
    public func restoreMissingBuiltins() throws -> Int {
        try paths.ensureDirectories()
        lock.lock()
        defer { lock.unlock() }
        let fm = FileManager.default
        var restored = 0
        let nowText = ISO8601DateFormatter().string(from: Date())
        for def in BuiltinIcons.allDefinitions {
            let destURL = paths.iconLibraryDirectory.appendingPathComponent(def.filename)
            let hasIndex = cachedIndex.items.contains { $0.id == def.id || $0.filename == def.filename }
            if !fm.fileExists(atPath: destURL.path) {
                let data = BuiltinIcons.imageData(for: def, pixelSize: 512)
                try AtomicFileStore.writeDataAtomically(data, to: destURL)
                if !hasIndex {
                    let entry = IconLibraryItem(
                        id: def.id,
                        name: def.name,
                        filename: def.filename,
                        group: def.group,
                        format: "PNG",
                        sizeBytes: Int64(data.count),
                        sha256: IconConverter.sha256Hex(of: data),
                        isBuiltin: true,
                        importedAt: nowText
                    )
                    cachedIndex.items.append(entry)
                }
                restored += 1
            } else if !hasIndex {
                let data = (try? Data(contentsOf: destURL)) ?? Data()
                let entry = IconLibraryItem(
                    id: def.id,
                    name: def.name,
                    filename: def.filename,
                    group: def.group,
                    format: "PNG",
                    sizeBytes: Int64(data.count),
                    sha256: IconConverter.sha256Hex(of: data),
                    isBuiltin: true,
                    importedAt: nowText
                )
                cachedIndex.items.append(entry)
                restored += 1
            }
        }
        if restored > 0 {
            try AtomicFileStore.writeJSON(cachedIndex, to: paths.iconLibraryIndexURL)
        }
        return restored
    }

    @discardableResult
    public func importFile(from sourceURL: URL, group: String = "用户导入", customName: String? = nil) throws -> IconLibraryItem {
        let validated = try IconConverter.validateIconFile(sourceURL)
        try paths.ensureDirectories()
        lock.lock()
        defer { lock.unlock() }
        let ext = sourceURL.pathExtension.lowercased()
        let filename = uniqueFilename(for: sourceURL.lastPathComponent)
        let destURL = paths.iconLibraryDirectory.appendingPathComponent(filename)
        try AtomicFileStore.writeDataAtomically(validated.data, to: destURL)

        let displayName = customName?.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalName = (displayName?.isEmpty == false)
            ? displayName!
            : sourceURL.deletingPathExtension().lastPathComponent
        let item = IconLibraryItem(
            id: "lib-\(UUID().uuidString.prefix(8).lowercased())",
            name: finalName,
            filename: filename,
            group: group,
            format: ext.uppercased(),
            sizeBytes: Int64(validated.data.count),
            sha256: validated.sha256,
            isBuiltin: false,
            importedAt: ISO8601DateFormatter().string(from: Date())
        )
        cachedIndex.items.insert(item, at: 0)
        try AtomicFileStore.writeJSON(cachedIndex, to: paths.iconLibraryIndexURL)
        return item
    }

    public func updateMetadata(id: String, name: String, group: String) throws -> IconLibraryItem {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            throw EngineError.iconFileInvalid("图标名称不能为空")
        }
        lock.lock()
        defer { lock.unlock() }
        guard let idx = cachedIndex.items.firstIndex(where: { $0.id == id }) else {
            throw EngineError.libraryItemNotFound(id)
        }
        cachedIndex.items[idx].name = trimmedName
        cachedIndex.items[idx].group = group
        let updated = cachedIndex.items[idx]
        try AtomicFileStore.writeJSON(cachedIndex, to: paths.iconLibraryIndexURL)
        return updated
    }

    @discardableResult
    public func delete(id: String, activeFallbackRef: String) throws -> IconLibraryItem {
        lock.lock()
        defer { lock.unlock() }
        guard let idx = cachedIndex.items.firstIndex(where: { $0.id == id }) else {
            throw EngineError.libraryItemNotFound(id)
        }
        let target = cachedIndex.items[idx]
        let fallbackName = Self.extractLibraryFilename(from: activeFallbackRef)
        if target.referenceURI == activeFallbackRef || (fallbackName != nil && target.filename == fallbackName) {
            throw EngineError.cannotDeleteActiveFallback(target.name)
        }
        let fileURL = paths.iconLibraryDirectory.appendingPathComponent(target.filename)
        if FileManager.default.fileExists(atPath: fileURL.path) {
            try FileManager.default.removeItem(at: fileURL)
        }
        cachedIndex.items.remove(at: idx)
        try AtomicFileStore.writeJSON(cachedIndex, to: paths.iconLibraryIndexURL)
        return target
    }

    private func uniqueFilename(for rawName: String) -> String {
        let url = URL(fileURLWithPath: rawName)
        let ext = url.pathExtension.lowercased()
        let rawStem = url.deletingPathExtension().lastPathComponent.lowercased()
        let allowed = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyz0123456789-_")
        let sanitizedStem = rawStem.unicodeScalars.map { allowed.contains($0) ? Character($0) : "-" }
            .reduce("") { $0 + String($1) }
            .trimmingCharacters(in: CharacterSet(charactersIn: "-"))
        let stem = sanitizedStem.isEmpty ? "icon" : sanitizedStem
        var candidate = "\(stem).\(ext)"
        var index = 2
        while cachedIndex.items.contains(where: { $0.filename == candidate }) {
            candidate = "\(stem)-\(index).\(ext)"
            index += 1
        }
        return candidate
    }
}
