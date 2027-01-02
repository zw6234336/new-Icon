import AppKit
import Foundation
import XCTest
@testable import NewIconCore

private final class RecordingApplier: IconApplying, @unchecked Sendable {
    var applied: [(appPath: String, iconURL: URL)] = []
    var restored: [String] = []
    var refreshCount = 0

    func applyDirect(iconURL: URL, toAppPath appPath: String) throws {
        applied.append((appPath, iconURL))
    }

    func restoreDirect(appPath: String) throws {
        restored.append(appPath)
    }

    func applyPrivilegedBatch(items: [PrivilegedBatchItem], cliExecutableURL: URL?) throws {
        for item in items {
            applied.append((item.appPath, URL(fileURLWithPath: item.iconPath)))
        }
    }

    func refreshDock() {
        refreshCount += 1
    }
}

private final class FailingApplier: IconApplying, @unchecked Sendable {
    let errorToThrow: Error

    init(error: Error) {
        self.errorToThrow = error
    }

    func applyDirect(iconURL: URL, toAppPath appPath: String) throws {
        throw errorToThrow
    }

    func restoreDirect(appPath: String) throws {
        throw errorToThrow
    }

    func applyPrivilegedBatch(items: [PrivilegedBatchItem], cliExecutableURL: URL?) throws {
        throw errorToThrow
    }

    func refreshDock() {}
}

final class NewIconCoreTests: XCTestCase {
    private var tempRoot: URL!

    override func setUpWithError() throws {
        tempRoot = FileManager.default.temporaryDirectory
            .appendingPathComponent("NewIconTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: tempRoot, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: tempRoot)
    }

    private func makeDummyApp(name: String, bundleId: String, version: String) throws -> URL {
        let appURL = tempRoot.appendingPathComponent("\(name).app", isDirectory: true)
        let contents = appURL.appendingPathComponent("Contents", isDirectory: true)
        let macOS = contents.appendingPathComponent("MacOS", isDirectory: true)
        try FileManager.default.createDirectory(at: macOS, withIntermediateDirectories: true)
        let plist: [String: Any] = [
            "CFBundleIdentifier": bundleId,
            "CFBundleName": name,
            "CFBundleDisplayName": name,
            "CFBundleShortVersionString": version,
            "CFBundleExecutable": name
        ]
        let plistData = try PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0)
        try plistData.write(to: contents.appendingPathComponent("Info.plist"))
        let binURL = macOS.appendingPathComponent(name)
        try Data("#!/bin/sh\nexit 0\n".utf8).write(to: binURL)
        try FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: binURL.path)
        let sign = Process()
        sign.executableURL = URL(fileURLWithPath: "/usr/bin/codesign")
        sign.arguments = ["--force", "--deep", "--sign", "-", appURL.path]
        try sign.run()
        sign.waitUntilExit()
        return appURL
    }

    private func makeDockPlist(appURLs: [URL], includeSystemApps: Bool) throws -> URL {
        var entries: [[String: Any]] = []
        for url in appURLs {
            entries.append([
                "tile-data": [
                    "file-label": url.deletingPathExtension().lastPathComponent,
                    "bundle-identifier": "test.\(url.deletingPathExtension().lastPathComponent)",
                    "file-data": [
                        "_CFURLString": url.absoluteString
                    ]
                ]
            ])
        }
        if includeSystemApps {
            entries.append([
                "tile-data": [
                    "file-label": "备忘录",
                    "bundle-identifier": "com.apple.Notes",
                    "file-data": ["_CFURLString": "file:///System/Applications/Notes.app/"]
                ]
            ])
            entries.append([
                "tile-data": [
                    "file-label": "Safari浏览器",
                    "bundle-identifier": "com.apple.Safari",
                    "file-data": ["_CFURLString": "file:///System/Volumes/Preboot/Cryptexes/App/System/Applications/Safari.app/"]
                ]
            ])
        }
        let plistURL = tempRoot.appendingPathComponent("dock.plist")
        let data = try PropertyListSerialization.data(fromPropertyList: ["persistent-apps": entries], format: .xml, options: 0)
        try data.write(to: plistURL)
        return plistURL
    }

    private func isolatedScanner(dockURL: URL, appsDirs: [URL] = []) -> DockScanner {
        DockScanner(dockPlistURL: dockURL, applicationDirectories: appsDirs, includeRunningApps: false)
    }

    func testMinimalMappingsDefaultsAndInvalidJSONPreservesPrevious() throws {
        let baseDir = tempRoot.appendingPathComponent("support", isDirectory: true)
        let dockURL = try makeDockPlist(appURLs: [], includeSystemApps: false)
        let engine = NewIconEngine(
            paths: AppPaths(baseDirectory: baseDir, dockPlistURL: dockURL),
            applier: RecordingApplier(),
            scanner: isolatedScanner(dockURL: dockURL)
        )

        let validText = """
        {
          "schema_version": 1,
          "mappings": [
            {
              "bundle_id": "com.example.demo",
              "icon": "library://midnight.png"
            }
          ]
        }
        """
        let doc = try engine.saveRawMappingsJSON(validText)
        XCTAssertEqual(doc.mappings.count, 1)
        XCTAssertTrue(doc.mappings[0].enabled)

        XCTAssertThrowsError(try engine.saveRawMappingsJSON("{ bad json"))
        XCTAssertEqual(engine.mappings.mappings.count, 1)
        XCTAssertEqual(engine.mappings.mappings[0].bundleId, "com.example.demo")
        XCTAssertNotNil(engine.lastConfigError)
    }

    func testDockScannerFiltersSystemApps() throws {
        let appsDir = tempRoot.appendingPathComponent("Applications", isDirectory: true)
        try FileManager.default.createDirectory(at: appsDir, withIntermediateDirectories: true)
        let pinnedApp = try makeDummyApp(name: "PinnedApp", bundleId: "com.example.pinned", version: "1.0.0")
        let recentApp = try makeDummyApp(name: "RecentApp", bundleId: "com.example.recent", version: "1.0.0")
        let installedAppURL = appsDir.appendingPathComponent("InstalledApp.app", isDirectory: true)
        let dummyInstalled = try makeDummyApp(name: "InstalledApp", bundleId: "com.example.installed", version: "1.0.0")
        try FileManager.default.moveItem(at: dummyInstalled, to: installedAppURL)

        let safariLink = appsDir.appendingPathComponent("Safari.app")
        try? FileManager.default.createSymbolicLink(
            atPath: safariLink.path,
            withDestinationPath: "/System/Volumes/Preboot/Cryptexes/App/System/Applications/Safari.app"
        )

        let dockEntries: [String: Any] = [
            "persistent-apps": [[
                "tile-data": [
                    "file-label": "PinnedApp",
                    "bundle-identifier": "com.example.pinned",
                    "file-data": ["_CFURLString": pinnedApp.absoluteString]
                ]
            ]],
            "recent-apps": [[
                "tile-data": [
                    "file-label": "RecentApp",
                    "bundle-identifier": "com.example.recent",
                    "file-data": ["_CFURLString": recentApp.absoluteString]
                ]
            ]]
        ]
        let dockURL = tempRoot.appendingPathComponent("dock.plist")
        let dockData = try PropertyListSerialization.data(fromPropertyList: dockEntries, format: .xml, options: 0)
        try dockData.write(to: dockURL)

        let result = try isolatedScanner(dockURL: dockURL, appsDirs: [appsDir]).scan()
        XCTAssertEqual(result.apps.count, 3)
        XCTAssertEqual(result.apps[0].bundleId, "com.example.pinned")
        XCTAssertEqual(result.apps[0].presence, .dockPinned)
        XCTAssertEqual(result.apps[1].bundleId, "com.example.recent")
        XCTAssertEqual(result.apps[1].presence, .dockRecent)
        XCTAssertEqual(result.apps[2].bundleId, "com.example.installed")
        XCTAssertEqual(result.apps[2].presence, .installed)
        XCTAssertFalse(result.apps.contains { $0.name.lowercased().contains("safari") })
        XCTAssertGreaterThanOrEqual(result.ignoredSystemCount, 1)

        let missingDock = tempRoot.appendingPathComponent("nonexistent-dock.plist")
        let noDockResult = try isolatedScanner(dockURL: missingDock, appsDirs: [appsDir]).scan()
        XCTAssertEqual(noDockResult.apps.count, 1)
        XCTAssertEqual(noDockResult.apps[0].bundleId, "com.example.installed")
    }

    func testLibraryBootstraps60BuiltinsAndProtectsActiveFallback() throws {
        let baseDir = tempRoot.appendingPathComponent("support", isDirectory: true)
        let dockURL = try makeDockPlist(appURLs: [], includeSystemApps: false)
        let engine = NewIconEngine(
            paths: AppPaths(baseDirectory: baseDir, dockPlistURL: dockURL),
            applier: RecordingApplier(),
            scanner: isolatedScanner(dockURL: dockURL)
        )

        let items = engine.library.list()
        XCTAssertEqual(items.count, 60)
        XCTAssertEqual(Set(items.map(\.id)).count, 60)
        XCTAssertEqual(Set(items.map(\.filename)).count, 60)
        XCTAssertTrue(items.contains { $0.filename == "unified-fallback.png" })
        XCTAssertTrue(items.contains { $0.filename == "aurora-blue.png" })
        XCTAssertTrue(items.contains { $0.filename == "terracotta.png" })

        let expectedGroups = ["AI", "开发", "办公", "运维", "设计创意", "影音娱乐", "系统工具", "社交通讯", "极简", "深海", "暖色", "纸感"]
        for group in expectedGroups {
            let groupItems = items.filter { $0.group == group }
            XCTAssertFalse(groupItems.isEmpty, "分组 \(group) 应包含内置图标")
            for item in groupItems {
                let data = try Data(contentsOf: engine.library.fileURL(for: item))
                XCTAssertGreaterThan(data.count, 1000)
                XCTAssertNotNil(NSImage(data: data))
            }
        }

        XCTAssertThrowsError(try engine.deleteLibraryIcon(id: "builtin-fallback")) { error in
            guard case EngineError.cannotDeleteActiveFallback = error else {
                XCTFail("期望返回 cannotDeleteActiveFallback，实际：\(error)")
                return
            }
        }
    }

    func testRecommendedGroupsForAppCategories() {
        XCTAssertEqual(IconLibraryStore.recommendedGroups(forAppName: "Cursor", bundleId: "com.todesktop.230313mzl4w4u92"), ["AI", "开发"])
        XCTAssertEqual(IconLibraryStore.recommendedGroups(forAppName: "Xcode", bundleId: "com.apple.dt.Xcode"), ["开发", "运维"])
        XCTAssertEqual(IconLibraryStore.recommendedGroups(forAppName: "Figma", bundleId: "com.figma.Desktop"), ["设计创意", "暖色"])
        XCTAssertEqual(IconLibraryStore.recommendedGroups(forAppName: "Spotify", bundleId: "com.spotify.client"), ["影音娱乐", "深海"])
    }

    func testImportFileExtractsValidPNGFromAppBundle() throws {
        let baseDir = tempRoot.appendingPathComponent("support", isDirectory: true)
        let paths = AppPaths(baseDirectory: baseDir, dockPlistURL: tempRoot.appendingPathComponent("dock.plist"))
        let store = IconLibraryStore(paths: paths)
        let appURL = try makeDummyApp(name: "IconSourceApp", bundleId: "com.example.iconsource", version: "1.0.0")

        let imported = try store.importFile(from: appURL, group: "用户导入")
        XCTAssertEqual(imported.format, "PNG")
        XCTAssertEqual(imported.group, "用户导入")
        XCTAssertFalse(imported.isBuiltin)
        XCTAssertTrue(imported.filename.hasSuffix(".png"))

        let data = try Data(contentsOf: store.fileURL(for: imported))
        XCTAssertGreaterThan(data.count, 1000)
        XCTAssertNotNil(NSImage(data: data))
        XCTAssertEqual(IconConverter.sha256Hex(of: data), imported.sha256)
    }

    func testBootstrapBuiltinsRefreshesOutdatedBuiltinAndPreservesUserImports() throws {
        let baseDir = tempRoot.appendingPathComponent("support", isDirectory: true)
        let paths = AppPaths(baseDirectory: baseDir, dockPlistURL: tempRoot.appendingPathComponent("dock.plist"))
        let store = IconLibraryStore(paths: paths)

        let sourcePNG = tempRoot.appendingPathComponent("custom-user.png")
        let customData = BuiltinIcons.imageData(for: BuiltinIcons.allDefinitions[0], pixelSize: 128)
        try customData.write(to: sourcePNG)
        let userItem = try store.importFile(from: sourcePNG, group: "用户导入", customName: "我的图标")
        let userFileURL = store.fileURL(for: userItem)
        let userBytesBefore = try Data(contentsOf: userFileURL)

        let builtinItem = try XCTUnwrap(store.item(id: "builtin-midnight"))
        let builtinFileURL = store.fileURL(for: builtinItem)
        let expectedSha = builtinItem.sha256
        let staleBytes = Data([0x01, 0x02, 0x03, 0x04])
        try staleBytes.write(to: builtinFileURL)

        var index = try AtomicFileStore.readJSON(IconLibraryIndex.self, from: paths.iconLibraryIndexURL)
        let idx = try XCTUnwrap(index.items.firstIndex { $0.id == "builtin-midnight" })
        index.items[idx].sha256 = "stale-sha256"
        index.items[idx].name = "旧名称"
        try AtomicFileStore.writeJSON(index, to: paths.iconLibraryIndexURL)

        store.reload()
        try store.bootstrapBuiltins()

        let refreshedBuiltin = try XCTUnwrap(store.item(id: "builtin-midnight"))
        let refreshedData = try Data(contentsOf: builtinFileURL)
        XCTAssertEqual(refreshedBuiltin.sha256, expectedSha)
        XCTAssertEqual(IconConverter.sha256Hex(of: refreshedData), expectedSha)
        XCTAssertEqual(refreshedBuiltin.name, builtinItem.name)

        let preservedUserItem = try XCTUnwrap(store.item(id: userItem.id))
        let userBytesAfter = try Data(contentsOf: userFileURL)
        XCTAssertEqual(preservedUserItem.name, "我的图标")
        XCTAssertEqual(preservedUserItem.sha256, userItem.sha256)
        XCTAssertEqual(userBytesAfter, userBytesBefore)
    }

    func testFallbackOnMissingIconDeleteIconDeleteMappingAndSwitchCascade() throws {
        let appA = try makeDummyApp(name: "AppA", bundleId: "com.example.a", version: "1.0.0")
        let appB = try makeDummyApp(name: "AppB", bundleId: "com.example.b", version: "1.0.0")
        let appC = try makeDummyApp(name: "AppC", bundleId: "com.example.c", version: "1.0.0")
        let dockURL = try makeDockPlist(appURLs: [appA, appB, appC], includeSystemApps: false)
        let baseDir = tempRoot.appendingPathComponent("support", isDirectory: true)
        let recorder = RecordingApplier()
        let engine = NewIconEngine(
            paths: AppPaths(baseDirectory: baseDir, dockPlistURL: dockURL),
            applier: recorder,
            scanner: isolatedScanner(dockURL: dockURL)
        )

        let scanned = try engine.scanner.scan().apps
        let infoA = scanned.first { $0.bundleId == "com.example.a" }!
        let infoB = scanned.first { $0.bundleId == "com.example.b" }!
        let infoC = scanned.first { $0.bundleId == "com.example.c" }!

        let statusA = try engine.applySingle(app: infoA, iconRef: "/tmp/does-not-exist-999.png")
        XCTAssertEqual(statusA, .fallbackApplied)
        XCTAssertEqual(recorder.applied.last?.iconURL.lastPathComponent, "unified-fallback.png")

        try engine.bindIcon(for: infoB, iconRef: "library://midnight.png", enabled: true)
        _ = try engine.deleteLibraryIcon(id: "builtin-midnight")
        XCTAssertEqual(engine.stateDoc.records[infoB.id]?.lastStatus, .fallbackApplied)

        try engine.bindIcon(for: infoC, iconRef: "library://ocean.png", enabled: true)
        try engine.removeMapping(for: infoC)
        XCTAssertEqual(engine.stateDoc.records[infoC.id]?.lastStatus, .fallbackApplied)
        XCTAssertTrue(recorder.restored.isEmpty)

        let updatedCount = try engine.setFallbackIcon(libraryId: "builtin-amber")
        XCTAssertEqual(updatedCount, 3)
        XCTAssertEqual(recorder.applied.last?.iconURL.lastPathComponent, "amber.png")
    }

    func testRealWorkspaceSetIconRestoreAndUpgradeRecoveryOnSandboxApp() throws {
        let appURL = try makeDummyApp(name: "SandboxApp", bundleId: "com.example.sandbox", version: "1.0.0")
        let dockURL = try makeDockPlist(appURLs: [appURL], includeSystemApps: false)
        let baseDir = tempRoot.appendingPathComponent("support", isDirectory: true)
        let realApplier = SystemIconApplier(allowDockRestart: false)
        let engine = NewIconEngine(
            paths: AppPaths(baseDirectory: baseDir, dockPlistURL: dockURL),
            applier: realApplier,
            scanner: isolatedScanner(dockURL: dockURL)
        )

        let info = try engine.scanner.scan().apps[0]
        try engine.bindIcon(for: info, iconRef: "library://ocean.png", enabled: true)
        let binHashBefore = try IconConverter.sha256Hex(ofFile: appURL.appendingPathComponent("Contents/MacOS/SandboxApp"))
        let status = try engine.applySingle(app: info, iconRef: "library://ocean.png")
        XCTAssertEqual(status, .applied)
        XCTAssertTrue(DockScanner.hasCustomIcon(atAppPath: appURL.path))
        let binHashAfter = try IconConverter.sha256Hex(ofFile: appURL.appendingPathComponent("Contents/MacOS/SandboxApp"))
        XCTAssertEqual(binHashBefore, binHashAfter)

        try FileManager.default.removeItem(at: appURL)
        _ = try makeDummyApp(name: "SandboxApp", bundleId: "com.example.sandbox", version: "2.0.0")
        XCTAssertFalse(DockScanner.hasCustomIcon(atAppPath: appURL.path))

        let recovered = engine.handleUpgradeCheck(forAppPath: appURL.path, trigger: "fsevents")
        XCTAssertTrue(recovered)
        XCTAssertTrue(DockScanner.hasCustomIcon(atAppPath: appURL.path))
        let logs = engine.loadLogs(limit: 20)
        XCTAssertTrue(logs.contains { $0.eventType == "auto_restore" && $0.result == "success" })

        try engine.restoreSingle(app: info)
        XCTAssertFalse(DockScanner.hasCustomIcon(atAppPath: appURL.path))
        let verifyAfterRestore = Process()
        verifyAfterRestore.executableURL = URL(fileURLWithPath: "/usr/bin/codesign")
        verifyAfterRestore.arguments = ["--verify", "--deep", "--strict", appURL.path]
        try verifyAfterRestore.run()
        verifyAfterRestore.waitUntilExit()
        XCTAssertEqual(verifyAfterRestore.terminationStatus, 0)
    }

    func testFSEventsWatcherDeliversDebouncedEvent() throws {
        let watchDir = tempRoot.appendingPathComponent("watch", isDirectory: true)
        try FileManager.default.createDirectory(at: watchDir, withIntermediateDirectories: true)
        let exp = expectation(description: "fsevents triggered")
        let watcher = FSEventsWatcher()
        var triggered = false
        watcher.start(paths: [watchDir.path], debounceSeconds: 0.25) { paths in
            if !triggered && !paths.isEmpty {
                triggered = true
                exp.fulfill()
            }
        }
        DispatchQueue.global().asyncAfter(deadline: .now() + 0.35) {
            let fileURL = watchDir.appendingPathComponent("ping.txt")
            try? Data("ok".utf8).write(to: fileURL)
        }
        wait(for: [exp], timeout: 5.0)
        watcher.stop()
    }

    func testPosixWritabilityAndPrivilegedErrorClassification() throws {
        let appURL = try makeDummyApp(name: "OwnerApp", bundleId: "com.example.owner", version: "1.0.0")
        XCTAssertTrue(DockScanner.isPosixWritableByCurrentUser(atPath: appURL.path))
        XCTAssertEqual(DockScanner.inspectOwnerAndTier(atPath: appURL.path).tier, .direct)

        let batch = [PrivilegedBatchItem(appPath: "/Applications/Antigravity.app", iconPath: "/tmp/icon.png")]
        let canceled = SystemIconApplier.classifyPrivilegedError(stderr: "User canceled. (-128)", exitCode: 1, items: batch)
        guard case .privilegeDenied = canceled else {
            XCTFail("期望识别为 privilegeDenied，实际：\(canceled)")
            return
        }

        let tccCN = SystemIconApplier.classifyPrivilegedError(stderr: "ERROR: 缺少 macOS「App 管理」权限", exitCode: 1, items: batch)
        guard case .appManagementPermissionRequired(let cnApp) = tccCN else {
            XCTFail("期望识别为 appManagementPermissionRequired，实际：\(tccCN)")
            return
        }
        XCTAssertEqual(cnApp, "Antigravity")

        let tccEN = SystemIconApplier.classifyPrivilegedError(stderr: "Operation not permitted", exitCode: 1, items: batch)
        guard case .appManagementPermissionRequired = tccEN else {
            XCTFail("期望识别为 appManagementPermissionRequired，实际：\(tccEN)")
            return
        }

        let other = SystemIconApplier.classifyPrivilegedError(stderr: "disk full", exitCode: 2, items: batch)
        guard case .applyFailed(let msg) = other else {
            XCTFail("期望识别为 applyFailed，实际：\(other)")
            return
        }
        XCTAssertEqual(msg, "disk full")
    }

    func testApplySingleFailureLogsAndNoFalseUpgradeAlert() throws {
        let appURL = try makeDummyApp(name: "MockApp", bundleId: "com.example.mock", version: "1.0.0")
        let dockURL = try makeDockPlist(appURLs: [appURL], includeSystemApps: false)
        let baseDir = tempRoot.appendingPathComponent("support", isDirectory: true)
        let failing = FailingApplier(error: EngineError.appManagementPermissionRequired("MockApp"))
        let engine = NewIconEngine(
            paths: AppPaths(baseDirectory: baseDir, dockPlistURL: dockURL),
            applier: failing,
            scanner: isolatedScanner(dockURL: dockURL)
        )

        let info = try engine.scanner.scan().apps[0]
        try engine.bindIcon(for: info, iconRef: "library://ocean.png", enabled: true)

        XCTAssertFalse(engine.handleUpgradeCheck(forAppPath: appURL.path, trigger: "fsevents"))
        XCTAssertFalse(engine.loadLogs(limit: 20).contains { $0.eventType == "auto_restore" })

        XCTAssertThrowsError(try engine.applySingle(app: info, iconRef: "library://ocean.png")) { error in
            guard case EngineError.appManagementPermissionRequired = error else {
                XCTFail("期望抛出 appManagementPermissionRequired，实际：\(error)")
                return
            }
        }
        XCTAssertEqual(engine.stateDoc.records[info.id]?.lastStatus, .failed)
        XCTAssertTrue(engine.loadLogs(limit: 20).contains { $0.eventType == "apply" && $0.result == "failed" })

        XCTAssertFalse(engine.handleUpgradeCheck(forAppPath: appURL.path, trigger: "fsevents"))
        XCTAssertFalse(engine.loadLogs(limit: 20).contains { $0.eventType == "auto_restore" })
    }

    func testOverviewSortsReplacedAppsFirst() throws {
        let alphaURL = try makeDummyApp(name: "AlphaApp", bundleId: "com.example.alpha", version: "1.0.0")
        let betaURL = try makeDummyApp(name: "BetaApp", bundleId: "com.example.beta", version: "1.0.0")
        let gammaURL = try makeDummyApp(name: "GammaApp", bundleId: "com.example.gamma", version: "1.0.0")
        let dockURL = try makeDockPlist(appURLs: [alphaURL, betaURL, gammaURL], includeSystemApps: false)
        let baseDir = tempRoot.appendingPathComponent("support", isDirectory: true)
        let engine = NewIconEngine(
            paths: AppPaths(baseDirectory: baseDir, dockPlistURL: dockURL),
            applier: SystemIconApplier(allowDockRestart: false),
            scanner: isolatedScanner(dockURL: dockURL)
        )

        let scanned = try engine.scanner.scan().apps
        let betaInfo = scanned.first { $0.bundleId == "com.example.beta" }!
        let gammaInfo = scanned.first { $0.bundleId == "com.example.gamma" }!

        try engine.bindIcon(for: betaInfo, iconRef: "library://ocean.png", enabled: true)
        try engine.bindIcon(for: gammaInfo, iconRef: "library://amber.png", enabled: true)
        _ = try engine.applySingle(app: gammaInfo, iconRef: "library://amber.png")

        let merged = try engine.scanAndMerge().items
        XCTAssertEqual(merged.map(\.info.bundleId), ["com.example.gamma", "com.example.beta", "com.example.alpha"])
    }
}
