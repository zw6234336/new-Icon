import AppKit
import Darwin
import Foundation

public struct DockScanner: Sendable {
    public let dockPlistURL: URL
    public let applicationDirectories: [URL]
    public let includeRunningApps: Bool

    public init(
        dockPlistURL: URL = AppPaths().dockPlistURL,
        applicationDirectories: [URL]? = nil,
        includeRunningApps: Bool = true
    ) {
        self.dockPlistURL = dockPlistURL
        if let applicationDirectories {
            self.applicationDirectories = applicationDirectories
        } else {
            let homeApps = FileManager.default.homeDirectoryForCurrentUser
                .appendingPathComponent("Applications", isDirectory: true)
            self.applicationDirectories = [
                URL(fileURLWithPath: "/Applications", isDirectory: true),
                homeApps
            ]
        }
        self.includeRunningApps = includeRunningApps
    }

    public static func resolvedPath(_ path: String) -> String {
        URL(fileURLWithPath: path).resolvingSymlinksInPath().standardized.path
    }

    public static func isSystemProtectedPath(_ path: String) -> Bool {
        let candidates = [
            URL(fileURLWithPath: path).standardized.path,
            resolvedPath(path)
        ]
        for normalized in candidates {
            if normalized.hasPrefix("/System/") || normalized == "/System" {
                return true
            }
            var st = stat()
            if lstat(normalized, &st) == 0 && (st.st_flags & UInt32(SF_RESTRICTED)) != 0 {
                return true
            }
        }
        return false
    }

    public static func hasCustomIcon(atAppPath path: String) -> Bool {
        let iconPath = (path as NSString).appendingPathComponent("Icon\r")
        return FileManager.default.fileExists(atPath: iconPath)
    }

    public static func readBundleInfo(atAppPath path: String) -> (bundleId: String, version: String, displayName: String)? {
        let infoURL = URL(fileURLWithPath: path).appendingPathComponent("Contents/Info.plist")
        guard let data = try? Data(contentsOf: infoURL),
              let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil) as? [String: Any],
              let bundleId = plist["CFBundleIdentifier"] as? String,
              !bundleId.isEmpty else {
            return nil
        }
        let version = (plist["CFBundleShortVersionString"] as? String)
            ?? (plist["CFBundleVersion"] as? String)
            ?? "0.0.0"
        let displayName = (plist["CFBundleDisplayName"] as? String)
            ?? (plist["CFBundleName"] as? String)
            ?? URL(fileURLWithPath: path).deletingPathExtension().lastPathComponent
        return (bundleId, version, displayName)
    }

    public static func isPosixWritableByCurrentUser(atPath path: String) -> Bool {
        var st = stat()
        guard lstat(path, &st) == 0 else {
            return false
        }
        if st.st_uid == geteuid() {
            return (st.st_mode & S_IWUSR) != 0
        }
        if (st.st_mode & S_IWOTH) != 0 {
            return true
        }
        if (st.st_mode & S_IWGRP) != 0 {
            if st.st_gid == getegid() {
                return true
            }
            let groupCount = Int(getgroups(0, nil))
            if groupCount > 0 {
                var groups = [gid_t](repeating: 0, count: groupCount)
                let actual = Int(getgroups(Int32(groupCount), &groups))
                if actual > 0 && groups.prefix(actual).contains(st.st_gid) {
                    return true
                }
            }
        }
        return false
    }

    public static func inspectOwnerAndTier(atPath path: String) -> (owner: String, tier: AppTier) {
        var st = stat()
        let ownerText: String
        if lstat(path, &st) == 0 {
            let userName = getpwuid(st.st_uid).map { String(cString: $0.pointee.pw_name) } ?? "\(st.st_uid)"
            let groupName = getgrgid(st.st_gid).map { String(cString: $0.pointee.gr_name) } ?? "\(st.st_gid)"
            ownerText = "\(userName):\(groupName)"
        } else {
            ownerText = "unknown"
        }
        let writable = Self.isPosixWritableByCurrentUser(atPath: path) || (access(path, W_OK) == 0)
        let tier: AppTier = writable ? .direct : .privileged
        return (ownerText, tier)
    }

    public func scan() throws -> DockScanResult {
        let root: [String: Any]
        if let data = try? Data(contentsOf: dockPlistURL),
           let parsed = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil) as? [String: Any] {
            root = parsed
        } else {
            root = [:]
        }

        let fm = FileManager.default
        var orderedApps: [DockAppInfo] = []
        var appIndexByKey: [String: Int] = [:]
        var ignoredKeys = Set<String>()
        var ignoredNames: [String] = []

        func registerIgnored(label: String, path: String) {
            let key = Self.resolvedPath(path)
            if ignoredKeys.insert(key).inserted {
                ignoredNames.append(label)
            }
        }

        func registerCandidate(path: String, fallbackLabel: String, plistBundleId: String, presence: AppPresence) {
            let resolved = Self.resolvedPath(path)
            if Self.isSystemProtectedPath(path) || Self.isSystemProtectedPath(resolved) {
                registerIgnored(label: fallbackLabel, path: path)
                return
            }
            guard fm.fileExists(atPath: resolved), resolved.hasSuffix(".app") else {
                return
            }
            let bundleInfo = Self.readBundleInfo(atAppPath: resolved)
            let bundleId = (bundleInfo?.bundleId).flatMap { $0.isEmpty ? nil : $0 } ?? plistBundleId
            let label = fallbackLabel.isEmpty ? (bundleInfo?.displayName ?? URL(fileURLWithPath: resolved).deletingPathExtension().lastPathComponent) : fallbackLabel
            let key = resolved

            if let existingIndex = appIndexByKey[key] {
                if presence.priority < orderedApps[existingIndex].presence.priority {
                    let old = orderedApps[existingIndex]
                    orderedApps[existingIndex] = DockAppInfo(
                        name: old.name,
                        bundleId: old.bundleId,
                        appPath: old.appPath,
                        owner: old.owner,
                        tier: old.tier,
                        bundleVersion: old.bundleVersion,
                        hasCustomIcon: old.hasCustomIcon,
                        presence: presence
                    )
                }
                return
            }

            let ownership = Self.inspectOwnerAndTier(atPath: resolved)
            let hasCustom = Self.hasCustomIcon(atAppPath: resolved)
            let version = bundleInfo?.version ?? "0.0.0"
            let info = DockAppInfo(
                name: label,
                bundleId: bundleId,
                appPath: resolved,
                owner: ownership.owner,
                tier: ownership.tier,
                bundleVersion: version,
                hasCustomIcon: hasCustom,
                presence: presence
            )
            appIndexByKey[key] = orderedApps.count
            orderedApps.append(info)
        }

        func scanPlistSection(_ sectionKey: String, presence: AppPresence) {
            let entries = root[sectionKey] as? [[String: Any]] ?? []
            for entry in entries {
                guard let tileData = entry["tile-data"] as? [String: Any] else { continue }
                let fileData = tileData["file-data"] as? [String: Any]
                let rawURLString = fileData?["_CFURLString"] as? String ?? ""
                guard let appURL = URL(string: rawURLString), appURL.isFileURL else { continue }
                let label = (tileData["file-label"] as? String)
                    ?? appURL.deletingPathExtension().lastPathComponent
                let plistBundleId = tileData["bundle-identifier"] as? String ?? ""
                registerCandidate(path: appURL.path, fallbackLabel: label, plistBundleId: plistBundleId, presence: presence)
            }
        }

        scanPlistSection("persistent-apps", presence: .dockPinned)
        scanPlistSection("recent-apps", presence: .dockRecent)

        if includeRunningApps {
            for running in NSWorkspace.shared.runningApplications {
                guard running.activationPolicy == .regular,
                      let bundleURL = running.bundleURL else { continue }
                let label = running.localizedName ?? bundleURL.deletingPathExtension().lastPathComponent
                registerCandidate(
                    path: bundleURL.path,
                    fallbackLabel: label,
                    plistBundleId: running.bundleIdentifier ?? "",
                    presence: .dockRunning
                )
            }
        }

        var installedCandidates: [(label: String, path: String)] = []
        for dirURL in applicationDirectories {
            guard let children = try? fm.contentsOfDirectory(
                at: dirURL,
                includingPropertiesForKeys: [.isDirectoryKey],
                options: [.skipsHiddenFiles]
            ) else { continue }
            for child in children {
                if child.pathExtension.lowercased() == "app" {
                    installedCandidates.append((child.deletingPathExtension().lastPathComponent, child.path))
                    continue
                }
                let isDir = (try? child.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) ?? false
                if isDir,
                   let nested = try? fm.contentsOfDirectory(
                       at: child,
                       includingPropertiesForKeys: nil,
                       options: [.skipsHiddenFiles]
                   ) {
                    for sub in nested where sub.pathExtension.lowercased() == "app" {
                        installedCandidates.append((sub.deletingPathExtension().lastPathComponent, sub.path))
                    }
                }
            }
        }

        installedCandidates.sort {
            $0.label.localizedCaseInsensitiveCompare($1.label) == .orderedAscending
        }
        for candidate in installedCandidates {
            registerCandidate(path: candidate.path, fallbackLabel: candidate.label, plistBundleId: "", presence: .installed)
        }

        let dockGroup = orderedApps.filter { $0.presence.isInDock }
        let installedGroup = orderedApps.filter { !$0.presence.isInDock }
        return DockScanResult(
            apps: dockGroup + installedGroup,
            ignoredSystemCount: ignoredNames.count,
            ignoredSystemNames: ignoredNames
        )
    }
}
