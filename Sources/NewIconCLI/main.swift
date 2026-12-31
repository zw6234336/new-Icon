import Foundation
import NewIconCore

let args = Array(CommandLine.arguments.dropFirst())
let command = args.first ?? "help"

func printJSON<T: Encodable>(_ value: T) {
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
    if let data = try? encoder.encode(value), let text = String(data: data, encoding: .utf8) {
        print(text)
    }
}

func optionValue(_ flag: String, in arguments: [String]) -> String? {
    guard let idx = arguments.firstIndex(of: flag), idx + 1 < arguments.count else {
        return nil
    }
    return arguments[idx + 1]
}

do {
    let engine = NewIconEngine()
    switch command {
    case "scan":
        let result = try engine.scanner.scan()
        if args.contains("--json") {
            printJSON(result)
        } else {
            let dockCount = result.apps.filter { $0.presence.isInDock }.count
            print("第三方应用总数：\(result.apps.count) 个（其中 Dock 展示中：\(dockCount) 个；已自动忽略系统内置应用：\(result.ignoredSystemCount) 个）")
            for app in result.apps {
                print("  [\(app.presence.displayName)][\(app.tier.displayName)] \(app.name) (\(app.bundleId)) v\(app.bundleVersion) custom=\(app.hasCustomIcon) | \(app.appPath)")
            }
        }

    case "apply-batch":
        guard let specPath = optionValue("--spec", in: args) else {
            throw EngineError.applyFailed("缺少 --spec 参数")
        }
        let spec = try AtomicFileStore.readJSON(PrivilegedBatchSpec.self, from: URL(fileURLWithPath: specPath))
        let applier = SystemIconApplier(allowDockRestart: false)
        for item in spec.items {
            try applier.applyDirect(iconURL: URL(fileURLWithPath: item.iconPath), toAppPath: item.appPath)
        }
        print("OK \(spec.items.count)")

    case "apply":
        if let appPath = optionValue("--app", in: args), let iconRef = optionValue("--icon", in: args) {
            guard let info = DockScanner.readBundleInfo(atAppPath: appPath) else {
                throw EngineError.applyFailed("无法解析应用信息：\(appPath)")
            }
            let ownership = DockScanner.inspectOwnerAndTier(atPath: appPath)
            let app = DockAppInfo(
                name: info.displayName,
                bundleId: info.bundleId,
                appPath: appPath,
                owner: ownership.owner,
                tier: ownership.tier,
                bundleVersion: info.version,
                hasCustomIcon: DockScanner.hasCustomIcon(atAppPath: appPath)
            )
            let status = try engine.applySingle(app: app, iconRef: iconRef)
            print("APPLIED status=\(status.rawValue)")
        } else if let bundleId = optionValue("--bundle-id", in: args) {
            let merged = try engine.scanAndMerge().items
            guard let item = merged.first(where: { $0.info.bundleId == bundleId }) else {
                throw EngineError.applyFailed("未找到应用：\(bundleId)")
            }
            let status = try engine.applySingle(app: item.info, iconRef: item.iconRef)
            print("APPLIED status=\(status.rawValue)")
        } else {
            let result = try engine.applyAllPending()
            print("APPLIED applied=\(result.appliedCount) fallback=\(result.fallbackCount) failed=\(result.failedCount)")
        }

    case "restore":
        if args.contains("--all") {
            let count = try engine.restoreAll(keepRulesDisabled: !args.contains("--clear-rules"))
            print("RESTORED count=\(count)")
        } else if let bundleId = optionValue("--bundle-id", in: args) {
            let scanned = try engine.scanner.scan().apps
            guard let app = scanned.first(where: { $0.bundleId == bundleId }) else {
                throw EngineError.applyFailed("未找到应用：\(bundleId)")
            }
            try engine.restoreSingle(app: app)
            print("RESTORED bundle_id=\(bundleId)")
        } else {
            throw EngineError.applyFailed("请指定 --bundle-id <id> 或 --all")
        }

    case "check":
        let count = try engine.checkAllManagedApps(trigger: optionValue("--trigger", in: args) ?? "manual")
        print("CHECKED restored=\(count)")

    case "library":
        let sub = args.count > 1 ? args[1] : "list"
        if sub == "list" {
            let items = engine.library.list()
            if args.contains("--json") {
                printJSON(items)
            } else {
                print("图标库总数：\(items.count)")
                for item in items {
                    print("  [\(item.group)] \(item.name) -> \(item.referenceURI) (\(item.formattedSize), builtin=\(item.isBuiltin))")
                }
            }
        } else {
            print("用法：new-icon-cli library list [--json]")
        }

    case "export-builtin-icons":
        guard args.count >= 2 else {
            throw EngineError.applyFailed("缺少输出目录参数")
        }
        let outputDir = URL(fileURLWithPath: args[1], isDirectory: true)
        let appIconURL = optionValue("--app-icon", in: args).map { URL(fileURLWithPath: $0) }
        try BuiltinIcons.exportBuiltinAssets(to: outputDir, appIconOutputURL: appIconURL, pixelSize: 512)
        print("EXPORTED \(BuiltinIcons.allDefinitions.count) icons to \(outputDir.path)")

    case "daemon-status":
        let status = engine.launchAgent.status()
        if args.contains("--json") {
            printJSON(status)
        } else {
            print("installed=\(status.installed) loaded=\(status.loaded) pid=\(status.pid.map(String.init) ?? "-") plist=\(status.plistPath)")
        }

    default:
        print("用法：new-icon-cli <scan|apply|apply-batch|restore|check|library|export-builtin-icons|daemon-status>")
    }
} catch {
    FileHandle.standardError.write(Data("ERROR: \(error.localizedDescription)\n".utf8))
    exit(1)
}
