import AppKit
import Darwin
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
            throw Self.diagnoseWriteFailure(appPath: appPath, operation: "NSWorkspace.setIcon")
        }
        NSWorkspace.shared.noteFileSystemChanged(appPath)
    }

    public func restoreDirect(appPath: String) throws {
        if DockScanner.isSystemProtectedPath(appPath) {
            throw EngineError.systemAppNotSupported(appPath)
        }
        let ok = NSWorkspace.shared.setIcon(nil, forFile: appPath, options: [])
        guard ok else {
            throw Self.diagnoseWriteFailure(appPath: appPath, operation: "NSWorkspace.setIcon(nil)")
        }
        NSWorkspace.shared.noteFileSystemChanged(appPath)
    }

    public static func diagnoseWriteFailure(appPath: String, operation: String) -> EngineError {
        let appName = URL(fileURLWithPath: appPath).deletingPathExtension().lastPathComponent
        if !FileManager.default.fileExists(atPath: appPath) {
            return .applyFailed("目标应用不存在：\(appPath)")
        }
        let iconFilePath = (appPath as NSString).appendingPathComponent("Icon\r")
        errno = 0
        let fd = open(iconFilePath, O_WRONLY | O_CREAT | O_EXCL, 0o644)
        if fd >= 0 {
            close(fd)
            unlink(iconFilePath)
        } else if errno == EPERM {
            return .appManagementPermissionRequired(appName)
        } else if errno == EEXIST {
            errno = 0
            let existingFd = open(iconFilePath, O_WRONLY)
            if existingFd >= 0 {
                close(existingFd)
            } else if errno == EPERM {
                return .appManagementPermissionRequired(appName)
            }
        }
        if DockScanner.isPosixWritableByCurrentUser(atPath: appPath) && access(appPath, W_OK) != 0 {
            return .appManagementPermissionRequired(appName)
        }
        return .applyFailed("\(operation) 返回失败：\(appPath)")
    }

    public static func classifyPrivilegedError(stderr: String, exitCode: Int32, items: [PrivilegedBatchItem]) -> EngineError {
        let trimmed = stderr.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.contains("-128")
            || trimmed.localizedCaseInsensitiveContains("user canceled")
            || trimmed.contains("用户已取消") {
            return .privilegeDenied("已取消管理员授权。")
        }
        if trimmed.contains("App 管理")
            || trimmed.localizedCaseInsensitiveContains("Operation not permitted") {
            let appName = items.first.map {
                URL(fileURLWithPath: $0.appPath).deletingPathExtension().lastPathComponent
            } ?? "目标应用"
            return .appManagementPermissionRequired(appName)
        }
        return .applyFailed(trimmed.isEmpty ? "管理员写入失败 (exit \(exitCode))" : trimmed)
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
            throw Self.classifyPrivilegedError(stderr: errText, exitCode: process.terminationStatus, items: items)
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
