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

    func testLibraryBootstraps11BuiltinsAndProtectsActiveFallback() throws {
        let baseDir = tempRoot.appendingPathComponent("support", isDirectory: true)
        let dockURL = try makeDockPlist(appURLs: [], includeSystemApps: false)
        let engine = NewIconEngine(
            paths: AppPaths(baseDirectory: baseDir, dockPlistURL: dockURL),
            applier: RecordingApplier(),
            scanner: isolatedScanner(dockURL: dockURL)
        )

        let items = engine.library.list()
        XCTAssertEqual(items.count, 27)
        XCTAssertTrue(items.contains { $0.filename == "unified-fallback.png" })
        XCTAssertTrue(items.contains { $0.filename == "aurora-blue.png" })
        XCTAssertTrue(items.contains { $0.filename == "terracotta.png" })
        for group in ["AI", "办公", "开发", "运维"] {
            let groupItems = items.filter { $0.group == group }
            XCTAssertEqual(groupItems.count, 4, "分组 \(group) 应包含 4 套内置图标")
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
}
