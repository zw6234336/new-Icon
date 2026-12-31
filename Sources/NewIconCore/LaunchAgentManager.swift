import Foundation

public struct LaunchAgentStatus: Codable, Sendable, Equatable {
    public let installed: Bool
    public let loaded: Bool
    public let plistPath: String
    public let pid: Int?

    public init(installed: Bool, loaded: Bool, plistPath: String, pid: Int?) {
        self.installed = installed
        self.loaded = loaded
        self.plistPath = plistPath
        self.pid = pid
    }
}

public struct LaunchAgentManager: Sendable {
    public static let label = "local.newicon.daemon"
    public let paths: AppPaths

    public init(paths: AppPaths = AppPaths()) {
        self.paths = paths
    }

    public func isInstalled() -> Bool {
        FileManager.default.fileExists(atPath: paths.launchAgentPlistURL.path)
    }

    public func install(daemonExecutableURL: URL) throws {
        let fm = FileManager.default
        try fm.createDirectory(at: paths.launchAgentsDirectory, withIntermediateDirectories: true)
        let stdoutURL = paths.baseDirectory.appendingPathComponent("daemon.stdout.log")
        let stderrURL = paths.baseDirectory.appendingPathComponent("daemon.stderr.log")
        let plist: [String: Any] = [
            "Label": Self.label,
            "ProgramArguments": [daemonExecutableURL.path],
            "RunAtLoad": true,
            "KeepAlive": true,
            "ProcessType": "Background",
            "StandardOutPath": stdoutURL.path,
            "StandardErrorPath": stderrURL.path
        ]
        let data = try PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0)
        try AtomicFileStore.writeDataAtomically(data, to: paths.launchAgentPlistURL)
        runLaunchctl(arguments: ["unload", paths.launchAgentPlistURL.path])
        runLaunchctl(arguments: ["load", paths.launchAgentPlistURL.path])
    }

    public func uninstall() throws {
        let plistPath = paths.launchAgentPlistURL.path
        if FileManager.default.fileExists(atPath: plistPath) {
            runLaunchctl(arguments: ["unload", plistPath])
            try FileManager.default.removeItem(atPath: plistPath)
        }
    }

    public func status() -> LaunchAgentStatus {
        let installed = isInstalled()
        let output = runLaunchctl(arguments: ["list", Self.label])
        let loaded = output.status == 0
        var parsedPid: Int?
        if loaded {
            let pattern = "\"PID\" = "
            if let range = output.stdout.range(of: pattern) {
                let tail = output.stdout[range.upperBound...]
                let digits = tail.prefix { $0.isNumber }
                parsedPid = Int(digits)
            }
        }
        return LaunchAgentStatus(
            installed: installed,
            loaded: loaded,
            plistPath: paths.launchAgentPlistURL.path,
            pid: parsedPid
        )
    }

    public static func locateDaemonExecutable() -> URL? {
        if let bundled = Bundle.main.executableURL?.deletingLastPathComponent().appendingPathComponent("new-icon-daemon"),
           FileManager.default.isExecutableFile(atPath: bundled.path) {
            return bundled
        }
        let currentDir = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
        let candidates = [
            currentDir.appendingPathComponent(".build/debug/new-icon-daemon"),
            currentDir.appendingPathComponent(".build/release/new-icon-daemon")
        ]
        for url in candidates where FileManager.default.isExecutableFile(atPath: url.path) {
            return url
        }
        return nil
    }

    @discardableResult
    private func runLaunchctl(arguments: [String]) -> (status: Int32, stdout: String) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/launchctl")
        process.arguments = arguments
        let outPipe = Pipe()
        process.standardOutput = outPipe
        process.standardError = Pipe()
        do {
            try process.run()
            process.waitUntilExit()
            let data = outPipe.fileHandleForReading.readDataToEndOfFile()
            return (process.terminationStatus, String(data: data, encoding: .utf8) ?? "")
        } catch {
            return (-1, "")
        }
    }
}
