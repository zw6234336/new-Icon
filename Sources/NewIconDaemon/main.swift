import Foundation
import NewIconCore

func sendLocalNotification(title: String, body: String) {
    let safeTitle = title.replacingOccurrences(of: "\"", with: "\\\"")
    let safeBody = body.replacingOccurrences(of: "\"", with: "\\\"")
    let script = "display notification \"\(safeBody)\" with title \"\(safeTitle)\""
    let process = Process()
    process.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
    process.arguments = ["-e", script]
    try? process.run()
}

let engine = NewIconEngine()
let watcher = FSEventsWatcher()

func watchPaths() -> [String] {
    let homeApps = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Applications").path
    return [
        "/Applications",
        homeApps,
        engine.paths.baseDirectory.path
    ]
}

engine.recordEvent(
    eventType: "daemon_start",
    appName: "后台守护",
    trigger: "manual",
    result: "success",
    message: "纯 FSEvents 事件驱动守护已启动（无定时轮询）。"
)

watcher.start(
    paths: watchPaths(),
    debounceSeconds: TimeInterval(engine.settings.debounceSeconds)
) { changedPaths in
    for path in changedPaths {
        if path == engine.paths.mappingsURL.path || path == engine.paths.settingsURL.path {
            engine.reloadAllFromDisk()
            continue
        }
        if path.hasSuffix(".app") {
            _ = engine.handleUpgradeCheck(forAppPath: path, trigger: "fsevents") { app in
                sendLocalNotification(
                    title: "NewIcon：应用升级待授权恢复",
                    body: "\(app.name) 图标已被升级重置，请打开 NewIcon 一键授权恢复。"
                )
            }
        }
    }
}

signal(SIGTERM) { _ in
    exit(0)
}
signal(SIGINT) { _ in
    exit(0)
}

RunLoop.main.run()
