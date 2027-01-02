import AppKit
import Foundation
import NewIconCore
import SwiftUI
import UniformTypeIdentifiers

enum NavigationTab: String, CaseIterable, Identifiable {
    case overview
    case library
    case mappings
    case daemon
    case settings

    var id: String { rawValue }

    var title: String {
        switch self {
        case .overview: return "应用图标总览"
        case .library: return "图标库"
        case .mappings: return "本地映射管理"
        case .daemon: return "自动守护与日志"
        case .settings: return "设置与备份还原"
        }
    }

    var systemImage: String {
        switch self {
        case .overview: return "square.grid.2x2"
        case .library: return "photo.on.rectangle.angled"
        case .mappings: return "doc.text"
        case .daemon: return "waveform.path.ecg"
        case .settings: return "gearshape"
        }
    }
}

@MainActor
final class AppViewModel: ObservableObject {
    let engine: NewIconEngine
    private let watcher = FSEventsWatcher()

    @Published var selectedTab: NavigationTab = .overview
    @Published var apps: [MergedAppItem] = []
    @Published var ignoredSystemCount: Int = 0
    @Published var libraryItems: [IconLibraryItem] = []
    @Published var logs: [EventLogEntry] = []
    @Published var settings: SettingsDocument = .defaultValue
    @Published var rawMappingsJSON: String = ""
    @Published var configError: String?
    @Published var daemonStatus: LaunchAgentStatus = LaunchAgentStatus(installed: false, loaded: false, plistPath: "", pid: nil)
    @Published var cacheSizeText: String = "0 KB"
    @Published var toastMessage: String?

    @Published var scopeFilter: String = "all"
    @Published var searchText: String = ""
    @Published var tierFilter: String = "all"
    @Published var statusFilter: String = "all"

    private var origIconCache: [String: NSImage] = [:]
    private var libraryImageCache: [String: NSImage] = [:]
    private var customImageCache: [String: NSImage] = [:]

    @Published var librarySearch: String = ""
    @Published var libraryGroup: String = "all"
    @Published var libraryUsageFilter: String = "all"

    @Published var logFilter: String = "all"

    @Published var pickerTargetApp: MergedAppItem?
    @Published var detailTargetApp: MergedAppItem?
    @Published var bindTargetLibraryItem: IconLibraryItem?
    @Published var editTargetLibraryItem: IconLibraryItem?
    @Published var deleteTargetLibraryItem: IconLibraryItem?
    @Published var showRestoreAllConfirm: Bool = false
    @Published var keepRulesOnRestoreAll: Bool = true
    @Published var activeAlertMessage: String?
    @Published var appManagementAlertMessage: String?

    private var hasBootstrapped = false

    init(engine: NewIconEngine = NewIconEngine()) {
        self.engine = engine
    }

    func bootstrap() {
        guard !hasBootstrapped else { return }
        hasBootstrapped = true
        refreshAll()
        syncWatcher()
    }

    func refreshAll() {
        engine.reloadAllFromDisk()
        settings = engine.settings
        configError = engine.lastConfigError
        rawMappingsJSON = engine.rawMappingsJSON()
        libraryItems = engine.library.list()
        logs = engine.loadLogs(limit: 200)
        daemonStatus = engine.launchAgent.status()
        let cacheBytes = IconConverter.cacheSizeBytes(in: engine.paths.iconsCacheDirectory)
        cacheSizeText = formatBytes(cacheBytes)
        do {
            let result = try engine.scanAndMerge()
            apps = result.items
            ignoredSystemCount = result.ignoredSystemCount
        } catch {
            activeAlertMessage = error.localizedDescription
        }
    }

    func syncWatcher() {
        if settings.autoWatch {
            let homeApps = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Applications").path
            let paths = ["/Applications", homeApps, engine.paths.baseDirectory.path]
            watcher.start(paths: paths, debounceSeconds: TimeInterval(settings.debounceSeconds)) { [weak self] changed in
                Task { @MainActor [weak self] in
                    self?.handleFSEvents(changed)
                }
            }
        } else {
            watcher.stop()
        }
    }

    private func handleFSEvents(_ changedPaths: [String]) {
        var didChange = false
        for path in changedPaths {
            if path == engine.paths.mappingsURL.path || path == engine.paths.settingsURL.path {
                refreshAll()
                continue
            }
            if path.hasSuffix(".app") {
                if engine.handleUpgradeCheck(forAppPath: path, trigger: "fsevents") {
                    didChange = true
                }
            }
        }
        if didChange {
            refreshAll()
            showToast("检测到应用升级，已自动恢复图标。")
        }
    }

    func showToast(_ message: String) {
        toastMessage = message
        Task { [weak self] in
            try? await Task.sleep(for: .seconds(3.5))
            if self?.toastMessage == message {
                self?.toastMessage = nil
            }
        }
    }

    var fallbackItem: IconLibraryItem? {
        engine.library.item(forRef: settings.fallbackIcon)
            ?? libraryItems.first { $0.referenceURI == BuiltinIcons.defaultFallbackRef }
            ?? libraryItems.first
    }

    var fallbackAppsCount: Int {
        apps.filter { $0.status == .fallbackApplied }.count
    }

    var pendingRecoveryCount: Int {
        apps.filter { $0.status == .needsAuth || $0.status == .upgradedPending || $0.status == .failed }.count
    }

    var dockAppsCount: Int {
        apps.filter { $0.info.presence.isInDock }.count
    }

    var filteredApps: [MergedAppItem] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return apps.filter { item in
            if scopeFilter == "dock" && !item.info.presence.isInDock {
                return false
            }
            if tierFilter != "all" && item.info.tier.rawValue != tierFilter {
                return false
            }
            if statusFilter != "all" && item.status.rawValue != statusFilter {
                return false
            }
            if !q.isEmpty {
                return item.info.name.lowercased().contains(q)
                    || item.info.bundleId.lowercased().contains(q)
                    || item.info.appPath.lowercased().contains(q)
            }
            return true
        }
    }

    var filteredLibraryItems: [IconLibraryItem] {
        let q = librarySearch.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return libraryItems.filter { item in
            if libraryGroup != "all" && item.group != libraryGroup {
                return false
            }
            let refs = referencedApps(for: item)
            if libraryUsageFilter == "used" && refs.isEmpty {
                return false
            }
            if libraryUsageFilter == "unused" && !refs.isEmpty {
                return false
            }
            if !q.isEmpty {
                return item.name.lowercased().contains(q)
                    || item.filename.lowercased().contains(q)
                    || item.group.lowercased().contains(q)
            }
            return true
        }
    }

    var filteredLogs: [EventLogEntry] {
        logs.filter { entry in
            if logFilter == "all" { return true }
            if logFilter == "failed" { return entry.result == "failed" }
            return entry.eventType == logFilter
        }
    }

    var mappingApps: [MergedAppItem] {
        apps.filter { !$0.iconRef.isEmpty }
    }

    func referencedApps(for item: IconLibraryItem) -> [MergedAppItem] {
        var result = apps.filter { $0.iconRef == item.referenceURI }
        if isActiveFallback(item) {
            let ids = Set(result.map(\.id))
            for app in apps where app.status == .fallbackApplied && !ids.contains(app.id) {
                result.append(app)
            }
        }
        return result
    }

    func isActiveFallback(_ item: IconLibraryItem) -> Bool {
        if item.referenceURI == settings.fallbackIcon {
            return true
        }
        if let activeName = IconLibraryStore.extractLibraryFilename(from: settings.fallbackIcon) {
            return item.filename == activeName
        }
        return false
    }

    func originalIcon(for appPath: String) -> NSImage {
        if let cached = origIconCache[appPath] {
            return cached
        }
        let icon = NSWorkspace.shared.icon(forFile: appPath)
        origIconCache[appPath] = icon
        return icon
    }

    var availableLibraryGroups: [String] {
        var groups: [String] = []
        var seen = Set<String>()
        for group in BuiltinIcons.orderedGroups {
            let trimmed = group.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty && seen.insert(trimmed).inserted {
                groups.append(trimmed)
            }
        }
        for item in libraryItems {
            let trimmed = item.group.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty && seen.insert(trimmed).inserted {
                groups.append(trimmed)
            }
        }
        return groups
    }

    func libraryCount(inGroup group: String) -> Int {
        group == "all" ? libraryItems.count : libraryItems.filter { $0.group == group }.count
    }

    func recommendedLibraryItems(for app: MergedAppItem) -> [IconLibraryItem] {
        let preferredGroups = IconLibraryStore.recommendedGroups(forAppName: app.info.name, bundleId: app.info.bundleId)
        let preferredSet = Set(preferredGroups)
        return libraryItems
            .filter { preferredSet.contains($0.group) }
            .sorted { lhs, rhs in
                let leftIdx = preferredGroups.firstIndex(of: lhs.group) ?? Int.max
                let rightIdx = preferredGroups.firstIndex(of: rhs.group) ?? Int.max
                if leftIdx != rightIdx {
                    return leftIdx < rightIdx
                }
                return lhs.name < rhs.name
            }
    }

    func customPreviewImage(for ref: String) -> NSImage? {
        if let cached = customImageCache[ref] {
            return cached
        }
        guard let url = engine.library.resolveIconURL(ref: ref),
              let image = try? IconConverter.loadImage(from: url) else {
            return nil
        }
        customImageCache[ref] = image
        return image
    }

    func libraryPreviewImage(for item: IconLibraryItem) -> NSImage? {
        let cacheKey = "\(item.filename):\(item.sha256)"
        if let cached = libraryImageCache[cacheKey] {
            return cached
        }
        let url = engine.library.fileURL(for: item)
        guard let image = NSImage(contentsOf: url) else {
            return nil
        }
        libraryImageCache[cacheKey] = image
        return image
    }

    func rescan() {
        origIconCache.removeAll()
        customImageCache.removeAll()
        libraryImageCache.removeAll()
        refreshAll()
        engine.recordEvent(
            eventType: "scan",
            appName: "应用扫描器",
            trigger: "manual",
            result: "success",
            message: "已扫描本机全部第三方应用共 \(apps.count) 项（其中 Dock 中 \(dockAppsCount) 项），自动忽略 \(ignoredSystemCount) 个系统内置应用。"
        )
        logs = engine.loadLogs(limit: 200)
        showToast("已重新扫描：共 \(apps.count) 个第三方应用（Dock 中 \(dockAppsCount) 个）。")
    }

    func openAppManagementSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_AppBundles") {
            NSWorkspace.shared.open(url)
        }
    }

    private func presentError(_ error: Error) {
        if let engineError = error as? EngineError,
           case .appManagementPermissionRequired = engineError {
            appManagementAlertMessage = engineError.localizedDescription
        } else {
            activeAlertMessage = error.localizedDescription
        }
    }

    func applySingle(_ item: MergedAppItem) {
        guard !item.iconRef.isEmpty else { return }
        do {
            let nextStatus = try engine.applySingle(app: item.info, iconRef: item.iconRef)
            origIconCache.removeValue(forKey: item.info.appPath)
            refreshAll()
            if nextStatus == .fallbackApplied {
                showToast("原图标已失效，\(item.info.name) 已自动切换为统一兜底图标。")
            } else {
                showToast("已无损应用 \(item.info.name) 图标。")
            }
        } catch {
            presentError(error)
            refreshAll()
        }
    }

    func applyAllPending() {
        do {
            let result = try engine.applyAllPending()
            refreshAll()
            if result.appliedCount + result.fallbackCount + result.failedCount == 0 {
                showToast("当前没有待应用或待恢复的绑定项。")
            } else {
                showToast("批量完成：生效 \(result.appliedCount) 项，兜底 \(result.fallbackCount) 项，待授权/失败 \(result.failedCount) 项。")
            }
        } catch {
            presentError(error)
            refreshAll()
        }
    }

    func bindAndOptionallyApply(app: MergedAppItem, iconRef: String, applyImmediately: Bool = false) {
        do {
            try engine.bindIcon(for: app.info, iconRef: iconRef, enabled: true)
            if applyImmediately {
                _ = try engine.applySingle(app: app.info, iconRef: iconRef)
            }
            refreshAll()
            showToast(applyImmediately ? "已绑定并应用 \(app.info.name)。" : "已绑定 \(app.info.name)，等待应用。")
        } catch {
            presentError(error)
            refreshAll()
        }
    }

    func bindLibraryItem(_ item: IconLibraryItem, toApps targetApps: [MergedAppItem], applyNow: Bool) {
        do {
            for app in targetApps {
                try engine.bindIcon(for: app.info, iconRef: item.referenceURI, enabled: true)
            }
            if applyNow {
                _ = try engine.applyAllPending()
            }
            refreshAll()
            showToast("已将「\(item.name)」绑定到 \(targetApps.count) 个应用。")
        } catch {
            presentError(error)
            refreshAll()
        }
    }

    func toggleEnabled(for item: MergedAppItem, enabled: Bool) {
        do {
            try engine.setMappingEnabled(for: item.info, enabled: enabled)
            refreshAll()
        } catch {
            activeAlertMessage = error.localizedDescription
        }
    }

    func removeMapping(_ item: MergedAppItem) {
        do {
            try engine.removeMapping(for: item.info)
            origIconCache.removeValue(forKey: item.info.appPath)
            refreshAll()
            showToast("已删除映射，\(item.info.name) 已自动切换为统一兜底图标。")
        } catch {
            presentError(error)
            refreshAll()
        }
    }

    func restoreSingle(_ item: MergedAppItem) {
        do {
            try engine.restoreSingle(app: item.info)
            origIconCache.removeValue(forKey: item.info.appPath)
            refreshAll()
            showToast("已显式还原 \(item.info.name) 的默认图标。")
        } catch {
            presentError(error)
            refreshAll()
        }
    }

    func restoreAll() {
        do {
            let count = try engine.restoreAll(keepRulesDisabled: keepRulesOnRestoreAll)
            origIconCache.removeAll()
            refreshAll()
            showToast("已显式还原 \(count) 个第三方应用。")
        } catch {
            presentError(error)
            refreshAll()
        }
    }

    func importFilesToLibrary(urls: [URL], group: String = "用户导入", bindToApp: MergedAppItem? = nil) {
        var imported: [IconLibraryItem] = []
        var errors: [String] = []
        for url in urls {
            do {
                let item = try engine.library.importFile(from: url, group: group)
                imported.append(item)
            } catch {
                errors.append("\(url.lastPathComponent)：\(error.localizedDescription)")
            }
        }
        if let bindToApp, let first = imported.first {
            try? engine.bindIcon(for: bindToApp.info, iconRef: first.referenceURI, enabled: true)
        }
        customImageCache.removeAll()
        libraryImageCache.removeAll()
        refreshAll()
        if !imported.isEmpty {
            showToast("已导入 \(imported.count) 张图标到 icon-library/。")
        }
        if !errors.isEmpty {
            activeAlertMessage = errors.joined(separator: "\n")
        }
    }

    func openImportPanel(multiple: Bool = true, bindToApp: MergedAppItem? = nil) {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = multiple
        panel.allowedContentTypes = [.png, .jpeg, .webP, .icns, .applicationBundle]
        panel.prompt = "导入到图标库"
        if panel.runModal() == .OK {
            importFilesToLibrary(urls: panel.urls, bindToApp: bindToApp)
        }
    }

    func batchImportDirectory() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.prompt = "选择图标目录并自动匹配"
        guard panel.runModal() == .OK, let dirURL = panel.url else { return }
        guard let files = try? FileManager.default.contentsOfDirectory(at: dirURL, includingPropertiesForKeys: nil) else {
            return
        }
        let iconFiles = files.filter { IconConverter.isSupportedExtension($0) }
        var matched = 0
        for fileURL in iconFiles {
            let stem = fileURL.deletingPathExtension().lastPathComponent.lowercased()
            if let app = apps.first(where: {
                $0.info.name.lowercased() == stem || $0.info.bundleId.lowercased() == stem
            }),
               let imported = try? engine.library.importFile(from: fileURL, group: "用户导入") {
                try? engine.bindIcon(for: app.info, iconRef: imported.referenceURI, enabled: true)
                matched += 1
            }
        }
        refreshAll()
        showToast("目录扫描完成：自动导入并匹配 \(matched) 个应用。")
    }

    func restoreBuiltinIcons() {
        do {
            let count = try engine.library.restoreMissingBuiltins()
            customImageCache.removeAll()
            libraryImageCache.removeAll()
            refreshAll()
            showToast(count > 0 ? "已恢复 \(count) 套缺失的内置图标。" : "全部 \(BuiltinIcons.allDefinitions.count) 套内置图标均已完整。")
        } catch {
            activeAlertMessage = error.localizedDescription
        }
    }

    func setFallbackIcon(_ item: IconLibraryItem) {
        do {
            let updated = try engine.setFallbackIcon(libraryId: item.id)
            refreshAll()
            showToast("已将「\(item.name)」设为统一兜底图标（同步刷新 \(updated) 项）。")
        } catch {
            activeAlertMessage = error.localizedDescription
        }
    }

    func saveLibraryMetadata(item: IconLibraryItem, name: String, group: String) {
        do {
            _ = try engine.library.updateMetadata(id: item.id, name: name, group: group)
            refreshAll()
            showToast("已更新图标「\(name)」。")
        } catch {
            activeAlertMessage = error.localizedDescription
        }
    }

    func deleteLibraryItem(_ item: IconLibraryItem) {
        do {
            let result = try engine.deleteLibraryIcon(id: item.id)
            customImageCache.removeAll()
            libraryImageCache.removeAll()
            refreshAll()
            if result.fallbackUpdatedApps.isEmpty {
                showToast("已从图标库删除「\(result.deleted.name)」。")
            } else {
                showToast("已删除「\(result.deleted.name)」，\(result.fallbackUpdatedApps.count) 个受影响应用已自动切换为统一兜底图标。")
            }
        } catch {
            presentError(error)
            refreshAll()
        }
    }

    func saveRawMappings() {
        do {
            _ = try engine.saveRawMappingsJSON(rawMappingsJSON)
            configError = nil
            refreshAll()
            showToast("mappings.json 已校验并热重载生效。")
        } catch {
            configError = error.localizedDescription
            logs = engine.loadLogs(limit: 200)
        }
    }

    func resetRawMappingsDraft() {
        rawMappingsJSON = engine.rawMappingsJSON()
        configError = nil
    }

    func updateSettings(_ next: SettingsDocument) {
        do {
            try engine.updateSettings(next)
            settings = engine.settings
            syncWatcher()
        } catch {
            activeAlertMessage = error.localizedDescription
        }
    }

    func toggleLaunchAgent(_ enabled: Bool) {
        do {
            if enabled {
                guard let daemonURL = LaunchAgentManager.locateDaemonExecutable() else {
                    throw EngineError.applyFailed("未找到后台守护程序 new-icon-daemon。")
                }
                try engine.launchAgent.install(daemonExecutableURL: daemonURL)
                showToast("已启用开机自启后台守护（纯 FSEvents 事件驱动）。")
            } else {
                try engine.launchAgent.uninstall()
                showToast("已卸载开机自启后台守护。")
            }
            var updated = settings
            updated.launchAtLogin = enabled
            try engine.updateSettings(updated)
            refreshAll()
        } catch {
            activeAlertMessage = error.localizedDescription
        }
    }

    func runManualCheck() {
        do {
            let restored = try engine.checkAllManagedApps(trigger: "manual")
            refreshAll()
            showToast("已完成按需检查，自动恢复 \(restored) 项。")
        } catch {
            activeAlertMessage = error.localizedDescription
        }
    }

    func clearCache() {
        do {
            try IconConverter.clearCache(in: engine.paths.iconsCacheDirectory)
            refreshAll()
            showToast("已清理 icons-cache/ 转换缓存。")
        } catch {
            activeAlertMessage = error.localizedDescription
        }
    }

    func revealInFinder(_ url: URL) {
        NSWorkspace.shared.activateFileViewerSelecting([url])
    }

    func copyText(_ text: String, label: String) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
        showToast("已复制\(label)")
    }

    private func formatBytes(_ bytes: Int64) -> String {
        if bytes < 1024 {
            return "\(bytes) B"
        } else if bytes < 1024 * 1024 {
            return "\(Int((Double(bytes) / 1024.0).rounded())) KB"
        }
        return String(format: "%.1f MB", Double(bytes) / (1024.0 * 1024.0))
    }
}
