import CoreServices
import Foundation

public final class FSEventsWatcher: @unchecked Sendable {
    private var stream: FSEventStreamRef?
    private let queue = DispatchQueue(label: "local.newicon.fsevents")
    private var pendingWorkItems: [String: DispatchWorkItem] = [:]
    private var debounceSeconds: TimeInterval = 3.0
    private var onPathsChanged: (([String]) -> Void)?

    public init() {}

    deinit {
        stop()
    }

    public var isRunning: Bool {
        stream != nil
    }

    public func start(paths: [String], debounceSeconds: TimeInterval = 3.0, onPathsChanged: @escaping ([String]) -> Void) {
        stop()
        let uniquePaths = Array(Set(paths.filter { FileManager.default.fileExists(atPath: $0) }))
        guard !uniquePaths.isEmpty else { return }

        self.debounceSeconds = max(0.2, debounceSeconds)
        self.onPathsChanged = onPathsChanged

        var context = FSEventStreamContext(
            version: 0,
            info: Unmanaged.passUnretained(self).toOpaque(),
            retain: nil,
            release: nil,
            copyDescription: nil
        )

        let flags = FSEventStreamCreateFlags(
            kFSEventStreamCreateFlagFileEvents
                | kFSEventStreamCreateFlagUseCFTypes
                | kFSEventStreamCreateFlagNoDefer
        )

        let callback: FSEventStreamCallback = { _, info, numEvents, eventPaths, _, _ in
            guard let info else { return }
            let watcher = Unmanaged<FSEventsWatcher>.fromOpaque(info).takeUnretainedValue()
            guard let cfPaths = unsafeBitCast(eventPaths, to: NSArray.self) as? [String] else { return }
            let slice = Array(cfPaths.prefix(numEvents))
            watcher.schedule(paths: slice)
        }

        guard let created = FSEventStreamCreate(
            kCFAllocatorDefault,
            callback,
            &context,
            uniquePaths as CFArray,
            FSEventStreamEventId(kFSEventStreamEventIdSinceNow),
            0.35,
            flags
        ) else {
            return
        }

        self.stream = created
        FSEventStreamSetDispatchQueue(created, queue)
        FSEventStreamStart(created)
    }

    public func stop() {
        queue.sync {
            for item in pendingWorkItems.values {
                item.cancel()
            }
            pendingWorkItems.removeAll()
        }
        if let active = stream {
            FSEventStreamStop(active)
            FSEventStreamInvalidate(active)
            FSEventStreamRelease(active)
            stream = nil
        }
    }

    private func schedule(paths: [String]) {
        queue.async { [weak self] in
            guard let self else { return }
            var bucketKeys = Set<String>()
            for rawPath in paths {
                let key = Self.collapseAppOrFilePath(rawPath)
                bucketKeys.insert(key)
            }
            for key in bucketKeys {
                self.pendingWorkItems[key]?.cancel()
                let work = DispatchWorkItem { [weak self] in
                    guard let self else { return }
                    self.pendingWorkItems.removeValue(forKey: key)
                    self.onPathsChanged?([key])
                }
                self.pendingWorkItems[key] = work
                self.queue.asyncAfter(deadline: .now() + self.debounceSeconds, execute: work)
            }
        }
    }

    private static func collapseAppOrFilePath(_ rawPath: String) -> String {
        let components = (rawPath as NSString).pathComponents
        if let appIndex = components.firstIndex(where: { $0.hasSuffix(".app") }) {
            let prefix = Array(components[...appIndex])
            return NSString.path(withComponents: prefix)
        }
        return rawPath
    }
}
