import Foundation

public enum AppTier: String, Codable, Sendable, CaseIterable {
    case direct
    case privileged

    public var displayName: String {
        switch self {
        case .direct: return "直接替换"
        case .privileged: return "需管理员授权"
        }
    }

    public var autoDetectDescription: String {
        switch self {
        case .direct: return "自动识别：直接替换（用户属主，无损写入）"
        case .privileged: return "自动识别：需管理员授权（root:wheel，无损写入）"
        }
    }
}

public enum AppStatus: String, Codable, Sendable, CaseIterable {
    case unbound
    case pendingApply = "pending_apply"
    case applied
    case fallbackApplied = "fallback_applied"
    case upgradedPending = "upgraded_pending"
    case needsAuth = "needs_auth"
    case failed
    case restored

    public var displayName: String {
        switch self {
        case .unbound: return "未绑定"
        case .pendingApply: return "已绑定未应用"
        case .applied: return "已生效"
        case .fallbackApplied: return "已切换兜底图标"
        case .upgradedPending: return "升级重置待恢复"
        case .needsAuth: return "待授权恢复"
        case .failed: return "应用失败"
        case .restored: return "已还原"
        }
    }
}

public enum PrivilegedAutoMode: String, Codable, Sendable, CaseIterable {
    case notifyThenApply = "notify_then_apply"
    case localHelper = "local_helper"

    public var displayName: String {
        switch self {
        case .notifyThenApply: return "通知等待手动授权（推荐，零打扰）"
        case .localHelper: return "预留免密本地助手静默恢复"
        }
    }
}

public enum AppPresence: String, Codable, Sendable, CaseIterable {
    case dockPinned = "dock_pinned"
    case dockRecent = "dock_recent"
    case dockRunning = "dock_running"
    case installed

    public var isInDock: Bool {
        self != .installed
    }

    public var displayName: String {
        switch self {
        case .dockPinned: return "Dock 固定"
        case .dockRecent: return "Dock 最近"
        case .dockRunning: return "Dock 运行中"
        case .installed: return "已安装"
        }
    }

    public var priority: Int {
        switch self {
        case .dockPinned: return 0
        case .dockRecent: return 1
        case .dockRunning: return 2
        case .installed: return 3
        }
    }
}

public struct DockAppInfo: Codable, Sendable, Equatable, Identifiable {
    public var id: String { bundleId.isEmpty ? appPath : bundleId }
    public let name: String
    public let bundleId: String
    public let appPath: String
    public let owner: String
    public let tier: AppTier
    public let bundleVersion: String
    public let hasCustomIcon: Bool
    public let presence: AppPresence

    public init(
        name: String,
        bundleId: String,
        appPath: String,
        owner: String,
        tier: AppTier,
        bundleVersion: String,
        hasCustomIcon: Bool,
        presence: AppPresence = .installed
    ) {
        self.name = name
        self.bundleId = bundleId
        self.appPath = appPath
        self.owner = owner
        self.tier = tier
        self.bundleVersion = bundleVersion
        self.hasCustomIcon = hasCustomIcon
        self.presence = presence
    }
}

public struct DockScanResult: Codable, Sendable, Equatable {
    public let apps: [DockAppInfo]
    public let ignoredSystemCount: Int
    public let ignoredSystemNames: [String]

    public init(apps: [DockAppInfo], ignoredSystemCount: Int, ignoredSystemNames: [String]) {
        self.apps = apps
        self.ignoredSystemCount = ignoredSystemCount
        self.ignoredSystemNames = ignoredSystemNames
    }
}

public struct MappingEntry: Codable, Sendable, Equatable {
    public var app: String?
    public var bundleId: String?
    public var icon: String
    public var enabled: Bool

    enum CodingKeys: String, CodingKey {
        case app
        case bundleId = "bundle_id"
        case icon
        case enabled
    }

    public init(app: String? = nil, bundleId: String? = nil, icon: String, enabled: Bool = true) {
        self.app = app
        self.bundleId = bundleId
        self.icon = icon
        self.enabled = enabled
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.app = try container.decodeIfPresent(String.self, forKey: .app)
        self.bundleId = try container.decodeIfPresent(String.self, forKey: .bundleId)
        self.icon = try container.decode(String.self, forKey: .icon)
        self.enabled = try container.decodeIfPresent(Bool.self, forKey: .enabled) ?? true
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(app, forKey: .app)
        try container.encodeIfPresent(bundleId, forKey: .bundleId)
        try container.encode(icon, forKey: .icon)
        try container.encode(enabled, forKey: .enabled)
    }
}

public struct MappingsDocument: Codable, Sendable, Equatable {
    public var schemaVersion: Int
    public var mappings: [MappingEntry]

    enum CodingKeys: String, CodingKey {
        case schemaVersion = "schema_version"
        case mappings
    }

    public init(schemaVersion: Int = 1, mappings: [MappingEntry] = []) {
        self.schemaVersion = schemaVersion
        self.mappings = mappings
    }

    public static let empty = MappingsDocument()
}

public struct SettingsDocument: Codable, Sendable, Equatable {
    public var autoWatch: Bool
    public var launchAtLogin: Bool
    public var debounceSeconds: Int
    public var autoRestartDock: Bool
    public var privilegedAutoMode: PrivilegedAutoMode
    public var fallbackIcon: String

    enum CodingKeys: String, CodingKey {
        case autoWatch = "auto_watch"
        case launchAtLogin = "launch_at_login"
        case debounceSeconds = "debounce_seconds"
        case autoRestartDock = "auto_restart_dock"
        case privilegedAutoMode = "privileged_auto_mode"
        case fallbackIcon = "fallback_icon"
    }

    public init(
        autoWatch: Bool = true,
        launchAtLogin: Bool = false,
        debounceSeconds: Int = 3,
        autoRestartDock: Bool = true,
        privilegedAutoMode: PrivilegedAutoMode = .notifyThenApply,
        fallbackIcon: String = "library://unified-fallback.png"
    ) {
        self.autoWatch = autoWatch
        self.launchAtLogin = launchAtLogin
        self.debounceSeconds = min(30, max(1, debounceSeconds))
        self.autoRestartDock = autoRestartDock
        self.privilegedAutoMode = privilegedAutoMode
        self.fallbackIcon = fallbackIcon
    }

    public static let defaultValue = SettingsDocument()
}

public struct StateRecord: Codable, Sendable, Equatable {
    public var detectedTier: AppTier
    public var lastBundleVersion: String
    public var lastIconSha256: String
    public var lastStatus: AppStatus
    public var lastAppliedAt: String
    public var lastNote: String
    public var activeIconRef: String

    enum CodingKeys: String, CodingKey {
        case detectedTier = "detected_tier"
        case lastBundleVersion = "last_bundle_version"
        case lastIconSha256 = "last_icon_sha256"
        case lastStatus = "last_status"
        case lastAppliedAt = "last_applied_at"
        case lastNote = "last_note"
        case activeIconRef = "active_icon_ref"
    }

    public init(
        detectedTier: AppTier,
        lastBundleVersion: String = "",
        lastIconSha256: String = "",
        lastStatus: AppStatus = .unbound,
        lastAppliedAt: String = "",
        lastNote: String = "",
        activeIconRef: String = ""
    ) {
        self.detectedTier = detectedTier
        self.lastBundleVersion = lastBundleVersion
        self.lastIconSha256 = lastIconSha256
        self.lastStatus = lastStatus
        self.lastAppliedAt = lastAppliedAt
        self.lastNote = lastNote
        self.activeIconRef = activeIconRef
    }
}

public struct StateDocument: Codable, Sendable, Equatable {
    public var records: [String: StateRecord]

    public init(records: [String: StateRecord] = [:]) {
        self.records = records
    }
}

public struct BackupRecord: Codable, Sendable, Equatable {
    public var originalAppPath: String
    public var hadCustomIcon: Bool
    public var backedUpAt: String

    enum CodingKeys: String, CodingKey {
        case originalAppPath = "original_app_path"
        case hadCustomIcon = "had_custom_icon"
        case backedUpAt = "backed_up_at"
    }

    public init(originalAppPath: String, hadCustomIcon: Bool, backedUpAt: String) {
        self.originalAppPath = originalAppPath
        self.hadCustomIcon = hadCustomIcon
        self.backedUpAt = backedUpAt
    }
}

public struct BackupsDocument: Codable, Sendable, Equatable {
    public var entries: [String: BackupRecord]

    public init(entries: [String: BackupRecord] = [:]) {
        self.entries = entries
    }
}

public struct IconLibraryItem: Codable, Sendable, Equatable, Identifiable {
    public var id: String
    public var name: String
    public var filename: String
    public var group: String
    public var format: String
    public var sizeBytes: Int64
    public var sha256: String
    public var isBuiltin: Bool
    public var importedAt: String

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case filename
        case group
        case format
        case sizeBytes = "size_bytes"
        case sha256
        case isBuiltin = "is_builtin"
        case importedAt = "imported_at"
    }

    public var referenceURI: String {
        "library://\(filename)"
    }

    public var formattedSize: String {
        if sizeBytes < 1024 {
            return "\(sizeBytes) B"
        } else if sizeBytes < 1024 * 1024 {
            return "\(Int((Double(sizeBytes) / 1024.0).rounded())) KB"
        }
        return String(format: "%.1f MB", Double(sizeBytes) / (1024.0 * 1024.0))
    }
}

public struct IconLibraryIndex: Codable, Sendable, Equatable {
    public var schemaVersion: Int
    public var items: [IconLibraryItem]

    enum CodingKeys: String, CodingKey {
        case schemaVersion = "schema_version"
        case items
    }

    public init(schemaVersion: Int = 1, items: [IconLibraryItem] = []) {
        self.schemaVersion = schemaVersion
        self.items = items
    }
}

public struct EventLogEntry: Codable, Sendable, Equatable, Identifiable {
    public var id: String
    public var timestamp: String
    public var level: String
    public var eventType: String
    public var bundleId: String
    public var appName: String
    public var tier: String
    public var trigger: String
    public var result: String
    public var durationMs: Int
    public var message: String

    enum CodingKeys: String, CodingKey {
        case id
        case timestamp
        case level
        case eventType = "event_type"
        case bundleId = "bundle_id"
        case appName = "app_name"
        case tier
        case trigger
        case result
        case durationMs = "duration_ms"
        case message
    }

    public init(
        id: String = UUID().uuidString,
        timestamp: String = ISO8601DateFormatter().string(from: Date()),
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
        self.id = id
        self.timestamp = timestamp
        self.level = level
        self.eventType = eventType
        self.bundleId = bundleId
        self.appName = appName
        self.tier = tier
        self.trigger = trigger
        self.result = result
        self.durationMs = durationMs
        self.message = message
    }
}

public struct MergedAppItem: Sendable, Equatable, Identifiable {
    public var id: String { info.id }
    public let info: DockAppInfo
    public let status: AppStatus
    public let enabled: Bool
    public let iconRef: String
    public let note: String

    public init(info: DockAppInfo, status: AppStatus, enabled: Bool, iconRef: String, note: String) {
        self.info = info
        self.status = status
        self.enabled = enabled
        self.iconRef = iconRef
        self.note = note
    }

    public var overviewSortRank: Int {
        switch status {
        case .applied, .fallbackApplied:
            return 0
        case .pendingApply, .needsAuth, .upgradedPending, .failed:
            return 1
        case .unbound, .restored:
            return info.hasCustomIcon ? 2 : 3
        }
    }
}

public struct PrivilegedBatchItem: Codable, Sendable {
    public let appPath: String
    public let iconPath: String

    public init(appPath: String, iconPath: String) {
        self.appPath = appPath
        self.iconPath = iconPath
    }
}

public struct PrivilegedBatchSpec: Codable, Sendable {
    public let items: [PrivilegedBatchItem]

    public init(items: [PrivilegedBatchItem]) {
        self.items = items
    }
}

public enum EngineError: Error, LocalizedError, Sendable {
    case dockPlistUnreadable(String)
    case systemAppNotSupported(String)
    case invalidMappingsJSON(String)
    case iconFileInvalid(String)
    case libraryItemNotFound(String)
    case cannotDeleteActiveFallback(String)
    case appManagementPermissionRequired(String)
    case privilegeDenied(String)
    case applyFailed(String)

    public var errorDescription: String? {
        switch self {
        case .dockPlistUnreadable(let detail):
            return "无法读取 Dock 配置：\(detail)"
        case .systemAppNotSupported(let path):
            return "不支持修改 macOS 系统内置应用：\(path)"
        case .invalidMappingsJSON(let detail):
            return "mappings.json 校验失败：\(detail)"
        case .iconFileInvalid(let detail):
            return "图标文件无效：\(detail)"
        case .libraryItemNotFound(let id):
            return "未在图标库中找到指定图标：\(id)"
        case .cannotDeleteActiveFallback(let name):
            return "无法删除当前设为全局兜底的图标「\(name)」，请先将其他图标设为兜底后再删除。"
        case .appManagementPermissionRequired(let appName):
            return "缺少 macOS「App 管理」权限，系统拦截了对「\(appName)」的图标写入。请在「系统设置 → 隐私与安全性 → App 管理」中勾选允许 NewIcon（若刚重新安装过 NewIcon，请先取消勾选再重新开启），然后重试。"
        case .privilegeDenied(let detail):
            return "管理员授权未完成或被取消：\(detail)"
        case .applyFailed(let detail):
            return "应用图标失败：\(detail)"
        }
    }
}
