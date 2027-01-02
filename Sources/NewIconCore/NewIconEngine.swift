import Foundation

public final class NewIconEngine: @unchecked Sendable {
    public let paths: AppPaths
    public let scanner: DockScanner
    public let library: IconLibraryStore
    public let applier: IconApplying
    public let launchAgent: LaunchAgentManager

    private let lock = NSLock()
    public private(set) var settings: SettingsDocument
    public private(set) var mappings: MappingsDocument
    public private(set) var stateDoc: StateDocument
    public private(set) var backupsDoc: BackupsDocument
    public private(set) var lastConfigError: String?

    public init(
        paths: AppPaths = AppPaths(),
        applier: IconApplying = SystemIconApplier(),
        scanner: DockScanner? = nil
    ) {
        self.paths = paths
        self.scanner = scanner ?? DockScanner(dockPlistURL: paths.dockPlistURL)
        self.library = IconLibraryStore(paths: paths)
        self.applier = applier
        self.launchAgent = LaunchAgentManager(paths: paths)
        try? paths.ensureDirectories()
        self.settings = (try? AtomicFileStore.readJSON(SettingsDocument.self, from: paths.settingsURL))
            ?? SettingsDocument.defaultValue
        self.mappings = (try? AtomicFileStore.readJSON(MappingsDocument.self, from: paths.mappingsURL))
            ?? MappingsDocument.empty
        self.stateDoc = (try? AtomicFileStore.readJSON(StateDocument.self, from: paths.stateURL))
            ?? StateDocument()
        self.backupsDoc = (try? AtomicFileStore.readJSON(BackupsDocument.self, from: paths.backupsURL))
            ?? BackupsDocument()
        if !FileManager.default.fileExists(atPath: paths.settingsURL.path) {
            try? AtomicFileStore.writeJSON(self.settings, to: paths.settingsURL)
        }
        if !FileManager.default.fileExists(atPath: paths.mappingsURL.path) {
            try? AtomicFileStore.writeJSON(self.mappings, to: paths.mappingsURL)
        }
    }

    public func reloadAllFromDisk() {
        library.reload()
        lock.lock()
        defer { lock.unlock() }
        if let loadedSettings = try? AtomicFileStore.readJSON(SettingsDocument.self, from: paths.settingsURL) {
            settings = loadedSettings
        }
        if let loadedState = try? AtomicFileStore.readJSON(StateDocument.self, from: paths.stateURL) {
            stateDoc = loadedState
        }
        if let loadedBackups = try? AtomicFileStore.readJSON(BackupsDocument.self, from: paths.backupsURL) {
            backupsDoc = loadedBackups
        }
        if FileManager.default.fileExists(atPath: paths.mappingsURL.path) {
            do {
                let parsed = try Self.parseAndValidateMappings(from: Data(contentsOf: paths.mappingsURL))
                mappings = parsed
                lastConfigError = nil
            } catch {
                lastConfigError = error.localizedDescription
            }
        }
    }

    public static func parseAndValidateMappings(from data: Data) throws -> MappingsDocument {
        let doc: MappingsDocument
        do {
            doc = try JSONDecoder().decode(MappingsDocument.self, from: data)
        } catch {
            throw EngineError.invalidMappingsJSON("JSON 语法或字段类型错误：\(error.localizedDescription)")
        }
        guard doc.schemaVersion == 1 else {
            throw EngineError.invalidMappingsJSON("schema_version 必须为 1")
        }
        for entry in doc.mappings {
            let hasId = !(entry.bundleId?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
            let hasApp = !(entry.app?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
            if !hasId && !hasApp {
                throw EngineError.invalidMappingsJSON("每条映射须至少包含 bundle_id 或 app 字段")
            }
            if entry.icon.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                throw EngineError.invalidMappingsJSON("icon 字段不能为空")
            }
        }
        return doc
    }

    public func rawMappingsJSON() -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        lock.lock()
        let snapshot = mappings
        lock.unlock()
        guard let data = try? encoder.encode(snapshot),
              let text = String(data: data, encoding: .utf8) else {
            return "{\n  \"schema_version\": 1,\n  \"mappings\": []\n}"
        }
        return text
    }

    public func saveRawMappingsJSON(_ text: String) throws -> MappingsDocument {
        guard let data = text.data(using: .utf8) else {
            throw EngineError.invalidMappingsJSON("无法将输入编码为 UTF-8")
        }
        do {
            let parsed = try Self.parseAndValidateMappings(from: data)
            lock.lock()
            mappings = parsed
            lastConfigError = nil
            lock.unlock()
            try AtomicFileStore.writeJSON(parsed, to: paths.mappingsURL)
            recordEvent(
                eventType: "config_reload",
                appName: "mappings.json",
                trigger: "config_watch",
                result: "success",
                message: "mappings.json 热重载成功，共 \(parsed.mappings.count) 条映射。"
            )
            return parsed
        } catch {
            lock.lock()
            lastConfigError = error.localizedDescription
            lock.unlock()
            recordEvent(
                level: "error",
                eventType: "config_reload",
                appName: "mappings.json",
                trigger: "config_watch",
                result: "failed",
                message: "校验失败，已保留旧配置：\(error.localizedDescription)"
            )
            throw error
        }
    }

    public func updateSettings(_ newSettings: SettingsDocument) throws {
        var normalized = newSettings
        normalized.debounceSeconds = min(30, max(1, normalized.debounceSeconds))
        lock.lock()
        settings = normalized
        lock.unlock()
        try AtomicFileStore.writeJSON(normalized, to: paths.settingsURL)
    }

    public func scanAndMerge() throws -> (items: [MergedAppItem], ignoredSystemCount: Int, ignoredSystemNames: [String]) {
        let scanResult = try scanner.scan()
        lock.lock()
        let currentMappings = mappings.mappings
        let currentState = stateDoc.records
        lock.unlock()

        var items: [MergedAppItem] = []
        for info in scanResult.apps {
            let matched = Self.findMapping(for: info, in: currentMappings)
            let rec = currentState[info.id]
            let status: AppStatus
            let enabled: Bool
            let iconRef: String
            let note: String

            if let rec, rec.lastStatus == .fallbackApplied {
                status = .fallbackApplied
                enabled = matched?.enabled ?? false
                iconRef = rec.activeIconRef.isEmpty ? settings.fallbackIcon : rec.activeIconRef
                note = rec.lastNote.isEmpty ? "已切换为统一兜底图标。" : rec.lastNote
            } else if let matched {
                enabled = matched.enabled
                iconRef = matched.icon
                if !matched.enabled {
                    status = (rec?.lastStatus == .restored) ? .restored : .pendingApply
                    note = rec?.lastNote ?? "映射已停用。"
                } else if let rec, rec.lastStatus == .needsAuth {
                    status = .needsAuth
                    note = rec.lastNote.isEmpty ? "升级后图标被重置，需要管理员授权恢复。" : rec.lastNote
                } else if let rec, rec.lastStatus == .failed {
                    status = .failed
                    note = rec.lastNote
                } else if info.hasCustomIcon,
                          let rec,
                          rec.lastStatus == .applied,
                          rec.activeIconRef == matched.icon {
                    status = .applied
                    note = rec.lastNote.isEmpty ? "已无损生效。" : rec.lastNote
                } else {
                    status = .pendingApply
                    note = info.tier == .direct ? "已绑定图标，点击应用即可无损写入。" : "归属 root:wheel，点击应用将合并管理员授权。"
                }
            } else {
                enabled = false
                iconRef = ""
                if let rec, rec.lastStatus == .restored {
                    status = .restored
                    note = rec.lastNote.isEmpty ? "已恢复应用默认图标。" : rec.lastNote
                } else {
                    status = .unbound
                    note = info.tier == .direct ? "用户属主可直写，不破坏代码签名。" : "归属 root:wheel，需要管理员授权写入。"
                }
            }

            items.append(MergedAppItem(info: info, status: status, enabled: enabled, iconRef: iconRef, note: note))
        }
        let sortedItems = items.enumerated().sorted { lhs, rhs in
            if lhs.element.overviewSortRank != rhs.element.overviewSortRank {
                return lhs.element.overviewSortRank < rhs.element.overviewSortRank
            }
            return lhs.offset < rhs.offset
        }.map(\.element)
        return (sortedItems, scanResult.ignoredSystemCount, scanResult.ignoredSystemNames)
    }

    public func bindIcon(for app: DockAppInfo, iconRef: String, enabled: Bool = true) throws {
        lock.lock()
        if let idx = mappings.mappings.firstIndex(where: { Self.matches($0, app: app) }) {
            mappings.mappings[idx].icon = iconRef
            mappings.mappings[idx].enabled = enabled
            mappings.mappings[idx].app = app.name
            mappings.mappings[idx].bundleId = app.bundleId
        } else {
            mappings.mappings.append(MappingEntry(app: app.name, bundleId: app.bundleId, icon: iconRef, enabled: enabled))
        }
        stateDoc.records[app.id] = StateRecord(
            detectedTier: app.tier,
            lastBundleVersion: app.bundleVersion,
            lastIconSha256: "",
            lastStatus: .pendingApply,
            lastAppliedAt: "",
            lastNote: "已绑定新图标，等待应用写入。",
            activeIconRef: iconRef
        )
        let snapshotMappings = mappings
        let snapshotState = stateDoc
        lock.unlock()
        try AtomicFileStore.writeJSON(snapshotMappings, to: paths.mappingsURL)
        try AtomicFileStore.writeJSON(snapshotState, to: paths.stateURL)
    }

    public func setMappingEnabled(for app: DockAppInfo, enabled: Bool) throws {
        lock.lock()
        if let idx = mappings.mappings.firstIndex(where: { Self.matches($0, app: app) }) {
            mappings.mappings[idx].enabled = enabled
        }
        let snapshot = mappings
        lock.unlock()
        try AtomicFileStore.writeJSON(snapshot, to: paths.mappingsURL)
    }

    public func activeFallbackURL() -> URL? {
        guard let url = library.resolveIconURL(ref: settings.fallbackIcon),
              (try? IconConverter.validateIconFile(url)) != nil else {
            _ = try? library.restoreMissingBuiltins()
            return library.resolveIconURL(ref: BuiltinIcons.defaultFallbackRef)
        }
        return url
    }

    public func resolveUsableIcon(for iconRef: String) -> (url: URL, usedFallback: Bool, effectiveRef: String)? {
        if let candidate = library.resolveIconURL(ref: iconRef),
           (try? IconConverter.validateIconFile(candidate)) != nil {
            return (candidate, false, iconRef)
        }
        guard let fbURL = activeFallbackURL() else {
            return nil
        }
        let fbRef = "fallback://\(fbURL.lastPathComponent)"
        return (fbURL, true, fbRef)
    }

    public func applySingle(app: DockAppInfo, iconRef: String, trigger: String = "manual") throws -> AppStatus {
        let start = Date()
        guard let resolved = resolveUsableIcon(for: iconRef) else {
            let err = EngineError.iconFileInvalid("原图标失效且无法找到统一兜底图标")
            updateStateRecord(for: app, status: .failed, sha: "", activeRef: iconRef, note: err.localizedDescription)
            recordEvent(
                level: "error",
                eventType: trigger == "fsevents" ? "auto_restore" : "apply",
                bundleId: app.bundleId,
                appName: app.name,
                tier: app.tier.rawValue,
                trigger: trigger,
                result: "failed",
                durationMs: Int(Date().timeIntervalSince(start) * 1000),
                message: err.localizedDescription
            )
            throw err
        }
        backupIfNeeded(for: app)
        do {
            if app.tier == .direct {
                try applier.applyDirect(iconURL: resolved.url, toAppPath: app.appPath)
            } else {
                try applier.applyPrivilegedBatch(
                    items: [PrivilegedBatchItem(appPath: app.appPath, iconPath: resolved.url.path)],
                    cliExecutableURL: nil
                )
            }
        } catch {
            let failStatus: AppStatus = {
                if case EngineError.privilegeDenied = error { return .needsAuth }
                return .failed
            }()
            let failResult = failStatus == .needsAuth ? "needs_auth" : "failed"
            let ms = Int(Date().timeIntervalSince(start) * 1000)
            updateStateRecord(for: app, status: failStatus, sha: "", activeRef: iconRef, note: error.localizedDescription)
            recordEvent(
                level: failStatus == .needsAuth ? "warn" : "error",
                eventType: trigger == "fsevents" ? "auto_restore" : "apply",
                bundleId: app.bundleId,
                appName: app.name,
                tier: app.tier.rawValue,
                trigger: trigger,
                result: failResult,
                durationMs: ms,
                message: error.localizedDescription
            )
            throw error
        }
        let sha = (try? IconConverter.sha256Hex(ofFile: resolved.url)) ?? ""
        let nextStatus: AppStatus = resolved.usedFallback ? .fallbackApplied : .applied
        let note = resolved.usedFallback
            ? "原图标源文件失效，已自动替换为统一兜底图标（不复原默认图标）。"
            : "已通过无损写入生效，不破坏代码签名。"
        updateStateRecord(for: app, status: nextStatus, sha: sha, activeRef: resolved.effectiveRef, note: note)
        applier.refreshDock()
        let ms = Int(Date().timeIntervalSince(start) * 1000)
        recordEvent(
            eventType: trigger == "fsevents" ? "auto_restore" : "apply",
            bundleId: app.bundleId,
            appName: app.name,
            tier: app.tier.rawValue,
            trigger: trigger,
            result: "success",
            durationMs: ms,
            message: note
        )
        return nextStatus
    }

    public func applyAllPending(trigger: String = "manual") throws -> (appliedCount: Int, fallbackCount: Int, failedCount: Int) {
        let start = Date()
        let merged = try scanAndMerge().items
        let targets = merged.filter {
            $0.enabled && ($0.status == .pendingApply || $0.status == .needsAuth || $0.status == .upgradedPending || $0.status == .restored)
        }
        guard !targets.isEmpty else { return (0, 0, 0) }

        var appliedCount = 0
        var fallbackCount = 0
        var failedCount = 0
        var firstAppManagementError: EngineError?
        var privilegedSpecs: [(item: MergedAppItem, url: URL, usedFallback: Bool, effectiveRef: String)] = []

        for target in targets {
            guard let resolved = resolveUsableIcon(for: target.iconRef) else {
                failedCount += 1
                updateStateRecord(for: target.info, status: .failed, sha: "", activeRef: target.iconRef, note: "原图标与兜底图标均不可用。")
                continue
            }
            backupIfNeeded(for: target.info)
            if target.info.tier == .direct {
                do {
                    try applier.applyDirect(iconURL: resolved.url, toAppPath: target.info.appPath)
                    let sha = (try? IconConverter.sha256Hex(ofFile: resolved.url)) ?? ""
                    let nextStatus: AppStatus = resolved.usedFallback ? .fallbackApplied : .applied
                    let note = resolved.usedFallback
                        ? "原图标源文件失效，已自动替换为统一兜底图标。"
                        : "已通过无损写入生效。"
                    updateStateRecord(for: target.info, status: nextStatus, sha: sha, activeRef: resolved.effectiveRef, note: note)
                    if resolved.usedFallback { fallbackCount += 1 } else { appliedCount += 1 }
                    recordEvent(
                        eventType: trigger == "fsevents" ? "auto_restore" : "apply",
                        bundleId: target.info.bundleId,
                        appName: target.info.name,
                        tier: target.info.tier.rawValue,
                        trigger: trigger,
                        result: "success",
                        message: note
                    )
                } catch {
                    failedCount += 1
                    if let engineErr = error as? EngineError, case .appManagementPermissionRequired = engineErr, firstAppManagementError == nil {
                        firstAppManagementError = engineErr
                    }
                    updateStateRecord(for: target.info, status: .failed, sha: "", activeRef: target.iconRef, note: error.localizedDescription)
                    recordEvent(
                        level: "error",
                        eventType: trigger == "fsevents" ? "auto_restore" : "apply",
                        bundleId: target.info.bundleId,
                        appName: target.info.name,
                        tier: target.info.tier.rawValue,
                        trigger: trigger,
                        result: "failed",
                        message: error.localizedDescription
                    )
                }
            } else {
                privilegedSpecs.append((target, resolved.url, resolved.usedFallback, resolved.effectiveRef))
            }
        }

        if !privilegedSpecs.isEmpty {
            let batchItems = privilegedSpecs.map { PrivilegedBatchItem(appPath: $0.item.info.appPath, iconPath: $0.url.path) }
            do {
                try applier.applyPrivilegedBatch(items: batchItems, cliExecutableURL: nil)
                for spec in privilegedSpecs {
                    let sha = (try? IconConverter.sha256Hex(ofFile: spec.url)) ?? ""
                    let nextStatus: AppStatus = spec.usedFallback ? .fallbackApplied : .applied
                    let note = spec.usedFallback
                        ? "原图标源文件失效，已通过合并授权替换为统一兜底图标。"
                        : "已完成管理员授权无损写入。"
                    updateStateRecord(for: spec.item.info, status: nextStatus, sha: sha, activeRef: spec.effectiveRef, note: note)
                    if spec.usedFallback { fallbackCount += 1 } else { appliedCount += 1 }
                    recordEvent(
                        eventType: trigger == "fsevents" ? "auto_restore" : "apply",
                        bundleId: spec.item.info.bundleId,
                        appName: spec.item.info.name,
                        tier: spec.item.info.tier.rawValue,
                        trigger: trigger,
                        result: "success",
                        message: note
                    )
                }
            } catch {
                failedCount += privilegedSpecs.count
                let isPrivilegeCancel: Bool = {
                    if case EngineError.privilegeDenied = error { return true }
                    return false
                }()
                if let engineErr = error as? EngineError, case .appManagementPermissionRequired = engineErr, firstAppManagementError == nil {
                    firstAppManagementError = engineErr
                }
                let failStatus: AppStatus = isPrivilegeCancel ? .needsAuth : .failed
                let failResult = isPrivilegeCancel ? "needs_auth" : "failed"
                let failLevel = isPrivilegeCancel ? "warn" : "error"
                for spec in privilegedSpecs {
                    updateStateRecord(for: spec.item.info, status: failStatus, sha: "", activeRef: spec.item.iconRef, note: error.localizedDescription)
                    recordEvent(
                        level: failLevel,
                        eventType: "apply",
                        bundleId: spec.item.info.bundleId,
                        appName: spec.item.info.name,
                        tier: spec.item.info.tier.rawValue,
                        trigger: trigger,
                        result: failResult,
                        message: error.localizedDescription
                    )
                }
            }
        }

        if appliedCount + fallbackCount > 0 {
            applier.refreshDock()
        }
        let ms = Int(Date().timeIntervalSince(start) * 1000)
        recordEvent(
            eventType: "apply",
            appName: "批量应用",
            trigger: trigger,
            result: failedCount == 0 ? "success" : "warn",
            durationMs: ms,
            message: "生效 \(appliedCount) 项，兜底 \(fallbackCount) 项，失败/待授权 \(failedCount) 项。"
        )
        if let appMgmtErr = firstAppManagementError {
            throw appMgmtErr
        }
        return (appliedCount, fallbackCount, failedCount)
    }

    public func removeMapping(for app: DockAppInfo, trigger: String = "manual") throws {
        lock.lock()
        mappings.mappings.removeAll { Self.matches($0, app: app) }
        let snapshot = mappings
        lock.unlock()
        try AtomicFileStore.writeJSON(snapshot, to: paths.mappingsURL)
        try applyFallbackIcon(to: app, reason: "映射已删除，已自动切换为统一兜底图标（不复原默认图标）。", trigger: trigger)
        applier.refreshDock()
    }

    public func deleteLibraryIcon(id: String) throws -> (deleted: IconLibraryItem, fallbackUpdatedApps: [DockAppInfo]) {
        guard library.item(id: id) != nil else {
            throw EngineError.libraryItemNotFound(id)
        }
        let currentFallback = settings.fallbackIcon
        let deleted = try library.delete(id: id, activeFallbackRef: currentFallback)
        let targetRef = deleted.referenceURI
        let scanned = (try? scanner.scan().apps) ?? []

        lock.lock()
        let affectedMappings = mappings.mappings.filter { $0.icon == targetRef }
        mappings.mappings.removeAll { $0.icon == targetRef }
        let snapshotMappings = mappings
        lock.unlock()
        try AtomicFileStore.writeJSON(snapshotMappings, to: paths.mappingsURL)

        var affectedApps: [DockAppInfo] = []
        for entry in affectedMappings {
            if let app = scanned.first(where: { Self.matches(entry, app: $0) }) {
                affectedApps.append(app)
            }
        }
        var privilegedSpecs: [PrivilegedBatchItem] = []
        let fbURL = activeFallbackURL()
        let fbRef = fbURL.map { "fallback://\($0.lastPathComponent)" } ?? BuiltinIcons.defaultFallbackRef

        for app in affectedApps {
            guard let url = fbURL else { continue }
            if app.tier == .direct {
                try? applier.applyDirect(iconURL: url, toAppPath: app.appPath)
                let sha = (try? IconConverter.sha256Hex(ofFile: url)) ?? ""
                let note = "关联图标「\(deleted.name)」已删除，已自动切换为统一兜底图标。"
                updateStateRecord(for: app, status: .fallbackApplied, sha: sha, activeRef: fbRef, note: note)
                recordEvent(eventType: "apply", bundleId: app.bundleId, appName: app.name, tier: app.tier.rawValue, trigger: "manual", result: "success", message: note)
            } else {
                privilegedSpecs.append(PrivilegedBatchItem(appPath: app.appPath, iconPath: url.path))
                let note = "关联图标「\(deleted.name)」已删除，待授权切换统一兜底图标。"
                updateStateRecord(for: app, status: .fallbackApplied, sha: "", activeRef: fbRef, note: note)
            }
        }
        if !privilegedSpecs.isEmpty {
            try? applier.applyPrivilegedBatch(items: privilegedSpecs, cliExecutableURL: nil)
        }
        if !affectedApps.isEmpty {
            applier.refreshDock()
        }
        return (deleted, affectedApps)
    }

    public func setFallbackIcon(libraryId: String) throws -> Int {
        guard let item = library.item(id: libraryId) else {
            throw EngineError.libraryItemNotFound(libraryId)
        }
        var updatedSettings = settings
        updatedSettings.fallbackIcon = item.referenceURI
        try updateSettings(updatedSettings)

        guard let url = library.resolveIconURL(ref: item.referenceURI) else {
            return 0
        }
        let scanned = (try? scanner.scan().apps) ?? []
        let fbRef = "fallback://\(item.filename)"
        var updatedCount = 0
        var privilegedSpecs: [(app: DockAppInfo, url: URL)] = []

        lock.lock()
        let currentState = stateDoc.records
        lock.unlock()

        for app in scanned {
            guard currentState[app.id]?.lastStatus == .fallbackApplied else { continue }
            if app.tier == .direct {
                try? applier.applyDirect(iconURL: url, toAppPath: app.appPath)
                let note = "已同步更新为新的统一兜底图标「\(item.name)」。"
                updateStateRecord(for: app, status: .fallbackApplied, sha: item.sha256, activeRef: fbRef, note: note)
                updatedCount += 1
            } else {
                privilegedSpecs.append((app, url))
            }
        }
        if !privilegedSpecs.isEmpty {
            try? applier.applyPrivilegedBatch(
                items: privilegedSpecs.map { PrivilegedBatchItem(appPath: $0.app.appPath, iconPath: $0.url.path) },
                cliExecutableURL: nil
            )
            for pair in privilegedSpecs {
                updateStateRecord(
                    for: pair.app,
                    status: .fallbackApplied,
                    sha: item.sha256,
                    activeRef: fbRef,
                    note: "已同步更新为新的统一兜底图标「\(item.name)」。"
                )
                updatedCount += 1
            }
        }
        if updatedCount > 0 {
            applier.refreshDock()
        }
        recordEvent(
            eventType: "config_reload",
            appName: "统一兜底图标",
            trigger: "manual",
            result: "success",
            message: "全局兜底图标已切换为「\(item.name)」，同步刷新 \(updatedCount) 个兜底应用。"
        )
        return updatedCount
    }

    public func restoreSingle(app: DockAppInfo) throws {
        if app.tier == .direct {
            try applier.restoreDirect(appPath: app.appPath)
        } else {
            throw EngineError.privilegeDenied("暂不支持免密还原 root:wheel 应用，请在终端执行或手动清除自定义图标。")
        }
        lock.lock()
        if let idx = mappings.mappings.firstIndex(where: { Self.matches($0, app: app) }) {
            mappings.mappings[idx].enabled = false
        }
        let snapshotMappings = mappings
        lock.unlock()
        try AtomicFileStore.writeJSON(snapshotMappings, to: paths.mappingsURL)
        updateStateRecord(for: app, status: .restored, sha: "", activeRef: "", note: "已移除自定义 Icon 资源，恢复默认图标。")
        applier.refreshDock()
        recordEvent(
            eventType: "restore",
            bundleId: app.bundleId,
            appName: app.name,
            tier: app.tier.rawValue,
            trigger: "manual",
            result: "success",
            message: "已显式还原默认图标。"
        )
    }

    public func restoreAll(keepRulesDisabled: Bool = true) throws -> Int {
        let scanned = try scanner.scan().apps
        var count = 0
        for app in scanned where app.tier == .direct && app.hasCustomIcon {
            try? applier.restoreDirect(appPath: app.appPath)
            updateStateRecord(for: app, status: .restored, sha: "", activeRef: "", note: "已恢复应用默认图标。")
            count += 1
        }
        lock.lock()
        if keepRulesDisabled {
            for idx in mappings.mappings.indices {
                mappings.mappings[idx].enabled = false
            }
        } else {
            mappings.mappings.removeAll()
        }
        let snapshotMappings = mappings
        lock.unlock()
        try AtomicFileStore.writeJSON(snapshotMappings, to: paths.mappingsURL)
        if count > 0 {
            applier.refreshDock()
        }
        recordEvent(
            eventType: "restore",
            appName: "全部受管应用",
            trigger: "manual",
            result: "success",
            message: "已显式还原 \(count) 个第三方应用，keepRulesDisabled=\(keepRulesDisabled)。"
        )
        return count
    }

    public func handleUpgradeCheck(forAppPath appPath: String, trigger: String = "fsevents", onNeedsAuth: ((DockAppInfo) -> Void)? = nil) -> Bool {
        if DockScanner.isSystemProtectedPath(appPath) {
            return false
        }
        guard let bundleInfo = DockScanner.readBundleInfo(atAppPath: appPath) else {
            return false
        }
        let ownership = DockScanner.inspectOwnerAndTier(atPath: appPath)
        let hasCustom = DockScanner.hasCustomIcon(atAppPath: appPath)
        let info = DockAppInfo(
            name: bundleInfo.displayName,
            bundleId: bundleInfo.bundleId,
            appPath: appPath,
            owner: ownership.owner,
            tier: ownership.tier,
            bundleVersion: bundleInfo.version,
            hasCustomIcon: hasCustom
        )

        lock.lock()
        let matched = Self.findMapping(for: info, in: mappings.mappings)
        let rec = stateDoc.records[info.id]
        lock.unlock()

        let isFallbackActive = (rec?.lastStatus == .fallbackApplied)
        let wasPreviouslyApplied = (rec?.lastStatus == .applied) || isFallbackActive
        guard wasPreviouslyApplied else { return false }
        if !isFallbackActive && matched?.enabled != true {
            return false
        }

        let versionChanged = (rec?.lastBundleVersion.isEmpty == false) && (rec?.lastBundleVersion != info.bundleVersion)
        if hasCustom && !versionChanged {
            return false
        }

        if info.tier == .privileged {
            let note = "检测到升级至 v\(info.bundleVersion) 后图标被重置，需要管理员授权恢复。"
            updateStateRecord(for: info, status: .needsAuth, sha: "", activeRef: matched?.icon ?? settings.fallbackIcon, note: note)
            recordEvent(
                level: "warn",
                eventType: "auto_restore",
                bundleId: info.bundleId,
                appName: info.name,
                tier: info.tier.rawValue,
                trigger: trigger,
                result: "needs_auth",
                message: note
            )
            onNeedsAuth?(info)
            return false
        }

        do {
            if isFallbackActive {
                try applyFallbackIcon(to: info, reason: "升级后已自动恢复统一兜底图标（v\(info.bundleVersion)）。", trigger: trigger)
                applier.refreshDock()
            } else if let ref = matched?.icon {
                _ = try applySingle(app: info, iconRef: ref, trigger: trigger)
            }
            return true
        } catch {
            updateStateRecord(for: info, status: .failed, sha: "", activeRef: matched?.icon ?? "", note: error.localizedDescription)
            recordEvent(
                level: "error",
                eventType: "auto_restore",
                bundleId: info.bundleId,
                appName: info.name,
                tier: info.tier.rawValue,
                trigger: trigger,
                result: "failed",
                message: error.localizedDescription
            )
            return false
        }
    }

    public func checkAllManagedApps(trigger: String = "manual") throws -> Int {
        reloadAllFromDisk()
        let scanned = try scanner.scan().apps
        var restoredCount = 0
        for app in scanned {
            if handleUpgradeCheck(forAppPath: app.appPath, trigger: trigger) {
                restoredCount += 1
            }
        }
        recordEvent(
            eventType: "scan",
            appName: "按需检查",
            trigger: trigger,
            result: "success",
            message: "已检查 \(scanned.count) 个第三方 Dock 应用，自动恢复 \(restoredCount) 项。"
        )
        return restoredCount
    }

    public func loadLogs(limit: Int = 200) -> [EventLogEntry] {
        AtomicFileStore.readEvents(from: paths.eventsLogURL, limit: limit)
    }

    public func applyFallbackIcon(to app: DockAppInfo, reason: String, trigger: String) throws {
        guard let fbURL = activeFallbackURL() else {
            throw EngineError.iconFileInvalid("找不到统一兜底图标文件")
        }
        let fbRef = "fallback://\(fbURL.lastPathComponent)"
        let sha = (try? IconConverter.sha256Hex(ofFile: fbURL)) ?? ""
        if app.tier == .direct {
            try applier.applyDirect(iconURL: fbURL, toAppPath: app.appPath)
        }
        updateStateRecord(for: app, status: .fallbackApplied, sha: sha, activeRef: fbRef, note: reason)
        recordEvent(
            eventType: trigger == "fsevents" ? "auto_restore" : "apply",
            bundleId: app.bundleId,
            appName: app.name,
            tier: app.tier.rawValue,
            trigger: trigger,
            result: "success",
            message: reason
        )
    }

    private func backupIfNeeded(for app: DockAppInfo) {
        lock.lock()
        let exists = backupsDoc.entries[app.id] != nil
        if !exists {
            backupsDoc.entries[app.id] = BackupRecord(
                originalAppPath: app.appPath,
                hadCustomIcon: app.hasCustomIcon,
                backedUpAt: ISO8601DateFormatter().string(from: Date())
            )
            let snapshot = backupsDoc
            lock.unlock()
            try? AtomicFileStore.writeJSON(snapshot, to: paths.backupsURL)
        } else {
            lock.unlock()
        }
    }

    private func updateStateRecord(for app: DockAppInfo, status: AppStatus, sha: String, activeRef: String, note: String) {
        lock.lock()
        stateDoc.records[app.id] = StateRecord(
            detectedTier: app.tier,
            lastBundleVersion: app.bundleVersion,
            lastIconSha256: sha,
            lastStatus: status,
            lastAppliedAt: ISO8601DateFormatter().string(from: Date()),
            lastNote: note,
            activeIconRef: activeRef
        )
        let snapshot = stateDoc
        lock.unlock()
        try? AtomicFileStore.writeJSON(snapshot, to: paths.stateURL)
    }

    public func recordEvent(
        level: String = "info",
        eventType: String,
        bundleId: String = "",
        appName: String,
        tier: String = "-",
        trigger: String,
        result: String,
        durationMs: Int = 0,
        message: String
    ) {
        let entry = EventLogEntry(
            level: level,
            eventType: eventType,
            bundleId: bundleId,
            appName: appName,
            tier: tier,
            trigger: trigger,
            result: result,
            durationMs: durationMs,
            message: message
        )
        try? AtomicFileStore.appendEvent(entry, to: paths.eventsLogURL, archiveURL: paths.eventsArchiveURL)
    }

    private static func matches(_ entry: MappingEntry, app: DockAppInfo) -> Bool {
        if let bid = entry.bundleId?.trimmingCharacters(in: .whitespacesAndNewlines),
           !bid.isEmpty,
           bid.caseInsensitiveCompare(app.bundleId) == .orderedSame {
            return true
        }
        if let name = entry.app?.trimmingCharacters(in: .whitespacesAndNewlines),
           !name.isEmpty,
           name.caseInsensitiveCompare(app.name) == .orderedSame {
            return true
        }
        return false
    }

    private static func findMapping(for app: DockAppInfo, in list: [MappingEntry]) -> MappingEntry? {
        if let byId = list.first(where: {
            guard let bid = $0.bundleId?.trimmingCharacters(in: .whitespacesAndNewlines), !bid.isEmpty else { return false }
            return bid.caseInsensitiveCompare(app.bundleId) == .orderedSame
        }) {
            return byId
        }
        return list.first(where: {
            guard let name = $0.app?.trimmingCharacters(in: .whitespacesAndNewlines), !name.isEmpty else { return false }
            return name.caseInsensitiveCompare(app.name) == .orderedSame
        })
    }
}
