import AppKit
import Foundation

public protocol IconApplying: Sendable {
    func applyDirect(iconURL: URL, toAppPath appPath: String) throws
    func restoreDirect(appPath: String) throws
    func applyPrivilegedBatch(items: [PrivilegedBatchItem], cliExecutableURL: URL?) throws
    func refreshDock()
}

public struct SystemIconApplier: IconApplying, Sendable {
    public let allowDockRestart: Bool

    public init(allowDockRestart: Bool = true) {
        self.allowDockRestart = allowDockRestart
    }

    public func applyDirect(iconURL: URL, toAppPath appPath: String) throws {
        if DockScanner.isSystemProtectedPath(appPath) {
            throw EngineError.systemAppNotSupported(appPath)
        }
        let image = try IconConverter.loadImage(from: iconURL)
        let ok = NSWorkspace.shared.setIcon(image, forFile: appPath, options: [])
        guard ok else {
            throw EngineError.applyFailed("NSWorkspace.setIcon 返回失败：\(appPath)")
        }
    }

    public func restoreDirect(appPath: String) throws {
        if DockScanner.isSystemProtectedPath(appPath) {
            throw EngineError.systemAppNotSupported(appPath)
        }
        let ok = NSWorkspace.shared.setIcon(nil, forFile: appPath, options: [])
        guard ok else {
            throw EngineError.applyFailed("NSWorkspace.setIcon(nil) 返回失败：\(appPath)")
        }
    }

    public func applyPrivilegedBatch(items: [PrivilegedBatchItem], cliExecutableURL: URL?) throws {
        guard !items.isEmpty else { return }
        for item in items {
            if DockScanner.isSystemProtectedPath(item.appPath) {
                throw EngineError.systemAppNotSupported(item.appPath)
            }
        }
        guard let cliURL = cliExecutableURL ?? Self.locateCLIExecutable(),
              FileManager.default.isExecutableFile(atPath: cliURL.path) else {
            throw EngineError.applyFailed("未找到可执行文件 new-icon-cli，无法执行管理员批量授权写入。")
        }

        let specURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("newicon-batch-\(UUID().uuidString).json")
        let spec = PrivilegedBatchSpec(items: items)
        try AtomicFileStore.writeJSON(spec, to: specURL)
        defer { try? FileManager.default.removeItem(at: specURL) }

        let cliQuoted = Self.shellSingleQuote(cliURL.path)
        let specQuoted = Self.shellSingleQuote(specURL.path)
        let shellCommand = "\(cliQuoted) apply-batch --spec \(specQuoted)"
        let appleScriptEscaped = shellCommand
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
        let script = "do shell script \"\(appleScriptEscaped)\" with administrator privileges"

        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
        process.arguments = ["-e", script]
        let errPipe = Pipe()
        process.standardError = errPipe
        try process.run()
        process.waitUntilExit()

        if process.terminationStatus != 0 {
            let errData = errPipe.fileHandleForReading.readDataToEndOfFile()
            let errText = String(data: errData, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            throw EngineError.privilegeDenied(errText.isEmpty ? "exit \(process.terminationStatus)" : errText)
        }
    }

    public func refreshDock() {
        guard allowDockRestart else { return }
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/killall")
        process.arguments = ["Dock"]
        try? process.run()
        process.waitUntilExit()
    }

    private static func shellSingleQuote(_ value: String) -> String {
        "'\(value.replacingOccurrences(of: "'", with: "'\\''"))'"
    }

    public static func locateCLIExecutable() -> URL? {
        if let bundled = Bundle.main.executableURL?.deletingLastPathComponent().appendingPathComponent("new-icon-cli"),
           FileManager.default.isExecutableFile(atPath: bundled.path) {
            return bundled
        }
        let currentDir = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
        let candidates = [
            currentDir.appendingPathComponent(".build/debug/new-icon-cli"),
            currentDir.appendingPathComponent(".build/release/new-icon-cli")
        ]
        for url in candidates where FileManager.default.isExecutableFile(atPath: url.path) {
            return url
        }
        return nil
    }
}
