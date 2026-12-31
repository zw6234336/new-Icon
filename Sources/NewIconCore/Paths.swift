import Foundation

public struct AppPaths: Sendable {
    public let baseDirectory: URL
    public let dockPlistURL: URL
    public let launchAgentsDirectory: URL

    public init(
        baseDirectory: URL? = nil,
        dockPlistURL: URL? = nil,
        launchAgentsDirectory: URL? = nil
    ) {
        let home = FileManager.default.homeDirectoryForCurrentUser
        self.baseDirectory = baseDirectory
            ?? home.appendingPathComponent("Library/Application Support/NewIcon", isDirectory: true)
        self.dockPlistURL = dockPlistURL
            ?? home.appendingPathComponent("Library/Preferences/com.apple.dock.plist")
        self.launchAgentsDirectory = launchAgentsDirectory
            ?? home.appendingPathComponent("Library/LaunchAgents", isDirectory: true)
    }

    public var mappingsURL: URL {
        baseDirectory.appendingPathComponent("mappings.json")
    }

    public var settingsURL: URL {
        baseDirectory.appendingPathComponent("settings.json")
    }

    public var stateURL: URL {
        baseDirectory.appendingPathComponent("state.json")
    }

    public var backupsURL: URL {
        baseDirectory.appendingPathComponent("backups.json")
    }

    public var eventsLogURL: URL {
        baseDirectory.appendingPathComponent("events.jsonl")
    }

    public var eventsArchiveURL: URL {
        baseDirectory.appendingPathComponent("events.jsonl.1")
    }

    public var iconsCacheDirectory: URL {
        baseDirectory.appendingPathComponent("icons-cache", isDirectory: true)
    }

    public var iconLibraryDirectory: URL {
        baseDirectory.appendingPathComponent("icon-library", isDirectory: true)
    }

    public var iconLibraryIndexURL: URL {
        iconLibraryDirectory.appendingPathComponent("index.json")
    }

    public var launchAgentPlistURL: URL {
        launchAgentsDirectory.appendingPathComponent("local.newicon.daemon.plist")
    }

    public func ensureDirectories() throws {
        let fm = FileManager.default
        try fm.createDirectory(at: baseDirectory, withIntermediateDirectories: true)
        try fm.createDirectory(at: iconsCacheDirectory, withIntermediateDirectories: true)
        try fm.createDirectory(at: iconLibraryDirectory, withIntermediateDirectories: true)
    }
}
