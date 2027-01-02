import AppKit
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
        let changed = try syncBuiltinsLocked()
        if changed > 0 || !FileManager.default.fileExists(atPath: paths.iconLibraryIndexURL.path) {
            try AtomicFileStore.writeJSON(cachedIndex, to: paths.iconLibraryIndexURL)
        }
    }

    @discardableResult
    public func restoreMissingBuiltins() throws -> Int {
        try paths.ensureDirectories()
        lock.lock()
        defer { lock.unlock() }
        let restored = try syncBuiltinsLocked()
        if restored > 0 {
            try AtomicFileStore.writeJSON(cachedIndex, to: paths.iconLibraryIndexURL)
        }
        return restored
    }

    private func syncBuiltinsLocked() throws -> Int {
        let fm = FileManager.default
        var updatedCount = 0
        let nowText = ISO8601DateFormatter().string(from: Date())

        for def in BuiltinIcons.allDefinitions {
            let destURL = paths.iconLibraryDirectory.appendingPathComponent(def.filename)
            let freshData = BuiltinIcons.imageData(for: def, pixelSize: 512)
            let freshSha = IconConverter.sha256Hex(of: freshData)
            let fileExists = fm.fileExists(atPath: destURL.path)
            let diskMatches: Bool
            if fileExists, let existingData = try? Data(contentsOf: destURL) {
                diskMatches = IconConverter.sha256Hex(of: existingData) == freshSha
            } else {
                diskMatches = false
            }

            if let idx = cachedIndex.items.firstIndex(where: { $0.id == def.id || $0.filename == def.filename }) {
                let existing = cachedIndex.items[idx]
                guard existing.isBuiltin else {
                    continue
                }
                if !fileExists || !diskMatches || existing.sha256 != freshSha || existing.group != def.group || existing.name != def.name {
                    try AtomicFileStore.writeDataAtomically(freshData, to: destURL)
                    cachedIndex.items[idx].name = def.name
                    cachedIndex.items[idx].group = def.group
                    cachedIndex.items[idx].sizeBytes = Int64(freshData.count)
                    cachedIndex.items[idx].sha256 = freshSha
                    updatedCount += 1
                }
                continue
            }

            if !fileExists || !diskMatches {
                try AtomicFileStore.writeDataAtomically(freshData, to: destURL)
            }
            let entry = IconLibraryItem(
                id: def.id,
                name: def.name,
                filename: def.filename,
                group: def.group,
                format: "PNG",
                sizeBytes: Int64(freshData.count),
                sha256: freshSha,
                isBuiltin: true,
                importedAt: nowText
            )
            cachedIndex.items.append(entry)
            updatedCount += 1
        }

        return updatedCount
    }

    @discardableResult
    public func importFile(from sourceURL: URL, group: String = "用户导入", customName: String? = nil) throws -> IconLibraryItem {
        let displayName = customName?.trimmingCharacters(in: .whitespacesAndNewlines)
        let stem = sourceURL.deletingPathExtension().lastPathComponent
        let finalName = (displayName?.isEmpty == false) ? displayName! : stem

        if sourceURL.pathExtension.lowercased() == "app" && FileManager.default.fileExists(atPath: sourceURL.path) {
            let pngData = try Self.extractAppIconPNGData(from: sourceURL, pixelSize: 512)
            let sha256 = IconConverter.sha256Hex(of: pngData)
            try paths.ensureDirectories()
            lock.lock()
            defer { lock.unlock() }
            let filename = uniqueFilename(for: "\(stem).png")
            let destURL = paths.iconLibraryDirectory.appendingPathComponent(filename)
            try AtomicFileStore.writeDataAtomically(pngData, to: destURL)

            let item = IconLibraryItem(
                id: "lib-\(UUID().uuidString.prefix(8).lowercased())",
                name: finalName,
                filename: filename,
                group: group,
                format: "PNG",
                sizeBytes: Int64(pngData.count),
                sha256: sha256,
                isBuiltin: false,
                importedAt: ISO8601DateFormatter().string(from: Date())
            )
            cachedIndex.items.insert(item, at: 0)
            try AtomicFileStore.writeJSON(cachedIndex, to: paths.iconLibraryIndexURL)
            return item
        }

        let validated = try IconConverter.validateIconFile(sourceURL)
        try paths.ensureDirectories()
        lock.lock()
        defer { lock.unlock() }
        let ext = sourceURL.pathExtension.lowercased()
        let filename = uniqueFilename(for: sourceURL.lastPathComponent)
        let destURL = paths.iconLibraryDirectory.appendingPathComponent(filename)
        try AtomicFileStore.writeDataAtomically(validated.data, to: destURL)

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

    public static func recommendedGroups(forAppName name: String, bundleId: String) -> [String] {
        let haystack = "\(name) \(bundleId)".lowercased()
        let asciiAlnum = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyz0123456789")
        let tokens = Set(
            haystack.components(separatedBy: asciiAlnum.inverted).filter { !$0.isEmpty }
        )

        let buckets: [(keywords: [String], groups: [String])] = [
            (["ai", "gpt", "claude", "gemini", "cursor", "antigravity", "ollama", "lmstudio", "chatbox", "copilot", "deepseek"], ["AI", "开发"]),
            (["docker", "orbstack", "podman", "k8s", "lens", "termius", "royal", "transmit", "cyberduck", "wireshark", "tailscale", "surge", "clash", "shadowrocket", "stats", "istat"], ["运维", "系统工具"]),
            (["xcode", "code", "studio", "term", "iterm", "warp", "ghostty", "kitty", "alacritty", "git", "fork", "sourcetree", "tower", "sequel", "tableplus", "dbeaver", "datagrip", "navicat", "postman", "insomnia", "apifox", "proxyman", "charles"], ["开发", "运维"]),
            (["figma", "sketch", "adobe", "photoshop", "illustrator", "blender", "cinema", "pixelmator", "affinity", "canva", "eagle", "screenflow", "capcut"], ["设计创意", "暖色"]),
            (["music", "spotify", "netease", "qqmusic", "vlc", "iina", "infuse", "plex", "podcast", "steam", "epic", "crossover", "tv", "player"], ["影音娱乐", "深海"]),
            (["wechat", "xinwechat", "qq", "telegram", "discord", "slack", "whatsapp", "zoom", "meeting", "tencentmeeting", "wemeet", "reeder", "netnewswire"], ["社交通讯", "办公"]),
            (["feishu", "lark", "dingtalk", "wecom", "notion", "obsidian", "logseq", "typora", "craft", "bear", "word", "excel", "powerpoint", "wps", "keynote", "pages", "numbers", "mail", "outlook", "spark", "calendar", "xmind", "mindnode", "pdf"], ["办公", "纸感"]),
            (["chrome", "arc", "firefox", "edge", "brave", "raycast", "alfred", "paste", "bob", "keka", "unarchiver", "cleanmymac", "lemon", "1password", "bitwarden", "finder"], ["系统工具", "极简"])
        ]

        for bucket in buckets where matchesBucket(haystack: haystack, tokens: tokens, keywords: bucket.keywords) {
            return bucket.groups
        }
        return ["AI", "极简"]
    }

    private static func matchesBucket(haystack: String, tokens: Set<String>, keywords: [String]) -> Bool {
        for keyword in keywords {
            if keyword == "ai" {
                if tokens.contains("ai") || tokens.contains(where: { $0.hasSuffix("ai") && $0.count >= 4 }) {
                    return true
                }
            } else if keyword == "git" {
                if tokens.contains(where: { $0.hasPrefix("git") }) {
                    return true
                }
            } else if keyword == "tv" || keyword == "word" || keyword == "qq" || keyword == "arc" {
                if tokens.contains(keyword) {
                    return true
                }
            } else if haystack.contains(keyword) {
                return true
            }
        }
        return false
    }

    private static func extractAppIconPNGData(from appURL: URL, pixelSize: Int) throws -> Data {
        let workspaceIcon = NSWorkspace.shared.icon(forFile: appURL.path)
        if let data = renderPNGData(from: workspaceIcon, pixelSize: pixelSize), !data.isEmpty {
            return data
        }
        if let fallbackImage = loadBundleIconImage(from: appURL),
           let data = renderPNGData(from: fallbackImage, pixelSize: pixelSize),
           !data.isEmpty {
            return data
        }
        throw EngineError.iconFileInvalid("无法从应用提取图标：\(appURL.lastPathComponent)")
    }

    private static func loadBundleIconImage(from appURL: URL) -> NSImage? {
        let infoURL = appURL.appendingPathComponent("Contents/Info.plist")
        guard let infoData = try? Data(contentsOf: infoURL),
              let plist = try? PropertyListSerialization.propertyList(from: infoData, format: nil) as? [String: Any],
              let rawIconFile = plist["CFBundleIconFile"] as? String else {
            return nil
        }
        let iconFile = rawIconFile.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !iconFile.isEmpty else {
            return nil
        }
        let resourcesURL = appURL.appendingPathComponent("Contents/Resources")
        let directURL = resourcesURL.appendingPathComponent(iconFile)
        if FileManager.default.fileExists(atPath: directURL.path), let image = NSImage(contentsOf: directURL) {
            return image
        }
        if URL(fileURLWithPath: iconFile).pathExtension.isEmpty {
            let icnsURL = resourcesURL.appendingPathComponent("\(iconFile).icns")
            if FileManager.default.fileExists(atPath: icnsURL.path), let image = NSImage(contentsOf: icnsURL) {
                return image
            }
        }
        return nil
    }

    private static func renderPNGData(from image: NSImage, pixelSize: Int) -> Data? {
        guard image.isValid, !image.representations.isEmpty else {
            return nil
        }
        let size = max(1, pixelSize)
        guard let rep = NSBitmapImageRep(
            bitmapDataPlanes: nil,
            pixelsWide: size,
            pixelsHigh: size,
            bitsPerSample: 8,
            samplesPerPixel: 4,
            hasAlpha: true,
            isPlanar: false,
            colorSpaceName: .deviceRGB,
            bytesPerRow: 0,
            bitsPerPixel: 0
        ) else {
            return nil
        }
        rep.size = NSSize(width: size, height: size)
        guard let context = NSGraphicsContext(bitmapImageRep: rep) else {
            return nil
        }
        NSGraphicsContext.saveGraphicsState()
        defer { NSGraphicsContext.restoreGraphicsState() }
        NSGraphicsContext.current = context
        context.imageInterpolation = .high
        context.cgContext.clear(CGRect(x: 0, y: 0, width: size, height: size))
        image.draw(
            in: NSRect(x: 0, y: 0, width: size, height: size),
            from: .zero,
            operation: .sourceOver,
            fraction: 1.0
        )
        context.flushGraphics()
        return rep.representation(using: .png, properties: [:])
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
