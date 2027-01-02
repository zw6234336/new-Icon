import AppKit
import CoreGraphics
import Foundation

public struct BuiltinIconDefinition: Sendable, Equatable {
    public let id: String
    public let name: String
    public let filename: String
    public let group: String
    public let startHex: String
    public let endHex: String
    public let strokeHex: String
    public let glyph: BuiltinGlyph

    public enum BuiltinGlyph: Sendable, Equatable {
        case fallback
        case midnight
        case ocean
        case slate
        case amber
        case jade
        case indigo
        case crimson
        case paper
        case auroraBlue
        case terracotta
        case aiSpark
        case aiNeural
        case aiBot
        case aiCube
        case aiAgent
        case aiPrompt
        case aiVision
        case aiVoice
        case officeDoc
        case officeChat
        case officeMail
        case officeSheet
        case officeCalendar
        case officeNotes
        case officeSlides
        case officeMindmap
        case devTerminal
        case devCode
        case devGit
        case devDb
        case devApi
        case devDocker
        case devBug
        case devPackage
        case devRocket
        case opsServer
        case opsNetwork
        case opsShield
        case opsMonitor
        case opsCloud
        case opsK8s
        case opsLog
        case opsAlert
        case designPalette
        case designVector
        case design3D
        case designPhoto
        case mediaMusic
        case mediaVideo
        case mediaPodcast
        case mediaGame
        case toolBrowser
        case toolClipboard
        case toolArchive
        case toolClean
        case socialIm
        case socialMeeting
        case socialRss
        case socialGlobe
        case brandAppIcon
    }
}

public enum BuiltinIcons {
    public static let defaultFallbackFilename = "unified-fallback.png"
    public static let defaultFallbackRef = "library://unified-fallback.png"
    public static let orderedGroups: [String] = [
        "AI",
        "开发",
        "办公",
        "运维",
        "设计创意",
        "影音娱乐",
        "系统工具",
        "社交通讯",
        "极简",
        "深海",
        "暖色",
        "纸感",
        "用户导入"
    ]

    public static let allDefinitions: [BuiltinIconDefinition] = [
        BuiltinIconDefinition(
            id: "builtin-fallback",
            name: "统一兜底图标",
            filename: "unified-fallback.png",
            group: "极简",
            startHex: "#4f46e5",
            endHex: "#312e81",
            strokeHex: "#e0e7ff",
            glyph: .fallback
        ),
        BuiltinIconDefinition(
            id: "builtin-midnight",
            name: "午夜极简",
            filename: "midnight.png",
            group: "极简",
            startHex: "#0f172a",
            endHex: "#334155",
            strokeHex: "#38bdf8",
            glyph: .midnight
        ),
        BuiltinIconDefinition(
            id: "builtin-ocean",
            name: "深海玻璃",
            filename: "ocean.png",
            group: "深海",
            startHex: "#0284c7",
            endHex: "#1e3a8a",
            strokeHex: "#f0f9ff",
            glyph: .ocean
        ),
        BuiltinIconDefinition(
            id: "builtin-slate",
            name: "石墨线框",
            filename: "slate.png",
            group: "极简",
            startHex: "#1f2937",
            endHex: "#111827",
            strokeHex: "#e5e7eb",
            glyph: .slate
        ),
        BuiltinIconDefinition(
            id: "builtin-amber",
            name: "琥珀暖色",
            filename: "amber.png",
            group: "暖色",
            startHex: "#d97706",
            endHex: "#9a3412",
            strokeHex: "#fef3c7",
            glyph: .amber
        ),
        BuiltinIconDefinition(
            id: "builtin-jade",
            name: "松青几何",
            filename: "jade.png",
            group: "极简",
            startHex: "#059669",
            endHex: "#065f46",
            strokeHex: "#ecfdf5",
            glyph: .jade
        ),
        BuiltinIconDefinition(
            id: "builtin-indigo",
            name: "靛蓝菱形",
            filename: "indigo.png",
            group: "深海",
            startHex: "#4338ca",
            endHex: "#1e1b4b",
            strokeHex: "#e0e7ff",
            glyph: .indigo
        ),
        BuiltinIconDefinition(
            id: "builtin-crimson",
            name: "绯红印章",
            filename: "crimson.png",
            group: "暖色",
            startHex: "#dc2626",
            endHex: "#7f1d1d",
            strokeHex: "#fee2e2",
            glyph: .crimson
        ),
        BuiltinIconDefinition(
            id: "builtin-paper",
            name: "素白纸感",
            filename: "paper.png",
            group: "纸感",
            startHex: "#f8fafc",
            endHex: "#cbd5e1",
            strokeHex: "#0f172a",
            glyph: .paper
        ),
        BuiltinIconDefinition(
            id: "builtin-aurora-blue",
            name: "极光蓝",
            filename: "aurora-blue.png",
            group: "深海",
            startHex: "#0ea5e9",
            endHex: "#6366f1",
            strokeHex: "#f8fafc",
            glyph: .auroraBlue
        ),
        BuiltinIconDefinition(
            id: "builtin-terracotta",
            name: "赤陶方印",
            filename: "terracotta.png",
            group: "暖色",
            startHex: "#ea580c",
            endHex: "#7c2d12",
            strokeHex: "#ffedd5",
            glyph: .terracotta
        ),
        BuiltinIconDefinition(
            id: "builtin-ai-spark",
            name: "AI 星芒",
            filename: "ai-spark.png",
            group: "AI",
            startHex: "#6d28d9",
            endHex: "#0891b2",
            strokeHex: "#f5f3ff",
            glyph: .aiSpark
        ),
        BuiltinIconDefinition(
            id: "builtin-ai-neural",
            name: "AI 神经网",
            filename: "ai-neural.png",
            group: "AI",
            startHex: "#0f172a",
            endHex: "#0d9488",
            strokeHex: "#99f6e4",
            glyph: .aiNeural
        ),
        BuiltinIconDefinition(
            id: "builtin-ai-bot",
            name: "AI 助手",
            filename: "ai-bot.png",
            group: "AI",
            startHex: "#4f46e5",
            endHex: "#0284c7",
            strokeHex: "#f0f9ff",
            glyph: .aiBot
        ),
        BuiltinIconDefinition(
            id: "builtin-ai-cube",
            name: "AI 算力魔方",
            filename: "ai-cube.png",
            group: "AI",
            startHex: "#18181b",
            endHex: "#7c3aed",
            strokeHex: "#e9d5ff",
            glyph: .aiCube
        ),
        BuiltinIconDefinition(
            id: "builtin-ai-agent",
            name: "AI 智能体",
            filename: "ai-agent.png",
            group: "AI",
            startHex: "#5b21b6",
            endHex: "#0ea5e9",
            strokeHex: "#f5f3ff",
            glyph: .aiAgent
        ),
        BuiltinIconDefinition(
            id: "builtin-ai-prompt",
            name: "提示词工坊",
            filename: "ai-prompt.png",
            group: "AI",
            startHex: "#9333ea",
            endHex: "#db2777",
            strokeHex: "#fdf4ff",
            glyph: .aiPrompt
        ),
        BuiltinIconDefinition(
            id: "builtin-ai-vision",
            name: "多模态视觉",
            filename: "ai-vision.png",
            group: "AI",
            startHex: "#0f766e",
            endHex: "#2563eb",
            strokeHex: "#f0fdfa",
            glyph: .aiVision
        ),
        BuiltinIconDefinition(
            id: "builtin-ai-voice",
            name: "语音大模型",
            filename: "ai-voice.png",
            group: "AI",
            startHex: "#1d4ed8",
            endHex: "#7c3aed",
            strokeHex: "#eff6ff",
            glyph: .aiVoice
        ),
        BuiltinIconDefinition(
            id: "builtin-office-doc",
            name: "智能文档",
            filename: "office-doc.png",
            group: "办公",
            startHex: "#2563eb",
            endHex: "#1e3a8a",
            strokeHex: "#eff6ff",
            glyph: .officeDoc
        ),
        BuiltinIconDefinition(
            id: "builtin-office-chat",
            name: "团队沟通",
            filename: "office-chat.png",
            group: "办公",
            startHex: "#10b981",
            endHex: "#047857",
            strokeHex: "#ecfdf5",
            glyph: .officeChat
        ),
        BuiltinIconDefinition(
            id: "builtin-office-mail",
            name: "邮件日程",
            filename: "office-mail.png",
            group: "办公",
            startHex: "#f97316",
            endHex: "#be123c",
            strokeHex: "#fff7ed",
            glyph: .officeMail
        ),
        BuiltinIconDefinition(
            id: "builtin-office-sheet",
            name: "数据表格",
            filename: "office-sheet.png",
            group: "办公",
            startHex: "#0d9488",
            endHex: "#115e59",
            strokeHex: "#f0fdfa",
            glyph: .officeSheet
        ),
        BuiltinIconDefinition(
            id: "builtin-office-calendar",
            name: "日程日历",
            filename: "office-calendar.png",
            group: "办公",
            startHex: "#ef4444",
            endHex: "#be123c",
            strokeHex: "#fff1f2",
            glyph: .officeCalendar
        ),
        BuiltinIconDefinition(
            id: "builtin-office-notes",
            name: "知识笔记",
            filename: "office-notes.png",
            group: "办公",
            startHex: "#f59e0b",
            endHex: "#c2410c",
            strokeHex: "#fffbeb",
            glyph: .officeNotes
        ),
        BuiltinIconDefinition(
            id: "builtin-office-slides",
            name: "演示汇报",
            filename: "office-slides.png",
            group: "办公",
            startHex: "#e11d48",
            endHex: "#7c3aed",
            strokeHex: "#fff1f2",
            glyph: .officeSlides
        ),
        BuiltinIconDefinition(
            id: "builtin-office-mindmap",
            name: "思维导图",
            filename: "office-mindmap.png",
            group: "办公",
            startHex: "#059669",
            endHex: "#0284c7",
            strokeHex: "#ecfdf5",
            glyph: .officeMindmap
        ),
        BuiltinIconDefinition(
            id: "builtin-dev-terminal",
            name: "极客终端",
            filename: "dev-terminal.png",
            group: "开发",
            startHex: "#111827",
            endHex: "#334155",
            strokeHex: "#38bdf8",
            glyph: .devTerminal
        ),
        BuiltinIconDefinition(
            id: "builtin-dev-code",
            name: "代码工坊",
            filename: "dev-code.png",
            group: "开发",
            startHex: "#0369a1",
            endHex: "#312e81",
            strokeHex: "#e0f2fe",
            glyph: .devCode
        ),
        BuiltinIconDefinition(
            id: "builtin-dev-git",
            name: "分支协作",
            filename: "dev-git.png",
            group: "开发",
            startHex: "#ea580c",
            endHex: "#991b1b",
            strokeHex: "#ffedd5",
            glyph: .devGit
        ),
        BuiltinIconDefinition(
            id: "builtin-dev-db",
            name: "数据引擎",
            filename: "dev-db.png",
            group: "开发",
            startHex: "#4338ca",
            endHex: "#1e1b4b",
            strokeHex: "#e0e7ff",
            glyph: .devDb
        ),
        BuiltinIconDefinition(
            id: "builtin-dev-api",
            name: "接口调试",
            filename: "dev-api.png",
            group: "开发",
            startHex: "#0284c7",
            endHex: "#0f766e",
            strokeHex: "#f0f9ff",
            glyph: .devApi
        ),
        BuiltinIconDefinition(
            id: "builtin-dev-docker",
            name: "容器编排",
            filename: "dev-docker.png",
            group: "开发",
            startHex: "#0369a1",
            endHex: "#1d4ed8",
            strokeHex: "#e0f2fe",
            glyph: .devDocker
        ),
        BuiltinIconDefinition(
            id: "builtin-dev-bug",
            name: "断点调试",
            filename: "dev-bug.png",
            group: "开发",
            startHex: "#be123c",
            endHex: "#7c2d12",
            strokeHex: "#ffe4e6",
            glyph: .devBug
        ),
        BuiltinIconDefinition(
            id: "builtin-dev-package",
            name: "构建产物",
            filename: "dev-package.png",
            group: "开发",
            startHex: "#d97706",
            endHex: "#b45309",
            strokeHex: "#fffbeb",
            glyph: .devPackage
        ),
        BuiltinIconDefinition(
            id: "builtin-dev-rocket",
            name: "极速发布",
            filename: "dev-rocket.png",
            group: "开发",
            startHex: "#4f46e5",
            endHex: "#ec4899",
            strokeHex: "#f8fafc",
            glyph: .devRocket
        ),
        BuiltinIconDefinition(
            id: "builtin-ops-server",
            name: "集群节点",
            filename: "ops-server.png",
            group: "运维",
            startHex: "#334155",
            endHex: "#0f172a",
            strokeHex: "#e2e8f0",
            glyph: .opsServer
        ),
        BuiltinIconDefinition(
            id: "builtin-ops-network",
            name: "零信任组网",
            filename: "ops-network.png",
            group: "运维",
            startHex: "#0284c7",
            endHex: "#172554",
            strokeHex: "#bae6fd",
            glyph: .opsNetwork
        ),
        BuiltinIconDefinition(
            id: "builtin-ops-shield",
            name: "安全密钥",
            filename: "ops-shield.png",
            group: "运维",
            startHex: "#b45309",
            endHex: "#451a03",
            strokeHex: "#fef3c7",
            glyph: .opsShield
        ),
        BuiltinIconDefinition(
            id: "builtin-ops-monitor",
            name: "监控观测",
            filename: "ops-monitor.png",
            group: "运维",
            startHex: "#065f46",
            endHex: "#090d16",
            strokeHex: "#6ee7b7",
            glyph: .opsMonitor
        ),
        BuiltinIconDefinition(
            id: "builtin-ops-cloud",
            name: "云原生网关",
            filename: "ops-cloud.png",
            group: "运维",
            startHex: "#0ea5e9",
            endHex: "#1e40af",
            strokeHex: "#f0f9ff",
            glyph: .opsCloud
        ),
        BuiltinIconDefinition(
            id: "builtin-ops-k8s",
            name: "容器集群",
            filename: "ops-k8s.png",
            group: "运维",
            startHex: "#2563eb",
            endHex: "#312e81",
            strokeHex: "#dbeafe",
            glyph: .opsK8s
        ),
        BuiltinIconDefinition(
            id: "builtin-ops-log",
            name: "日志审计",
            filename: "ops-log.png",
            group: "运维",
            startHex: "#334155",
            endHex: "#0f172a",
            strokeHex: "#38bdf8",
            glyph: .opsLog
        ),
        BuiltinIconDefinition(
            id: "builtin-ops-alert",
            name: "告警巡检",
            filename: "ops-alert.png",
            group: "运维",
            startHex: "#047857",
            endHex: "#064e3b",
            strokeHex: "#6ee7b7",
            glyph: .opsAlert
        ),
        BuiltinIconDefinition(
            id: "builtin-design-palette",
            name: "色彩画板",
            filename: "design-palette.png",
            group: "设计创意",
            startHex: "#ec4899",
            endHex: "#8b5cf6",
            strokeHex: "#fdf2f8",
            glyph: .designPalette
        ),
        BuiltinIconDefinition(
            id: "builtin-design-vector",
            name: "矢量钢笔",
            filename: "design-vector.png",
            group: "设计创意",
            startHex: "#6366f1",
            endHex: "#0f172a",
            strokeHex: "#e0e7ff",
            glyph: .designVector
        ),
        BuiltinIconDefinition(
            id: "builtin-design-3d",
            name: "三维建模",
            filename: "design-3d.png",
            group: "设计创意",
            startHex: "#0891b2",
            endHex: "#4f46e5",
            strokeHex: "#ecfeff",
            glyph: .design3D
        ),
        BuiltinIconDefinition(
            id: "builtin-design-photo",
            name: "影像暗房",
            filename: "design-photo.png",
            group: "设计创意",
            startHex: "#18181b",
            endHex: "#3f3f46",
            strokeHex: "#f4f4f5",
            glyph: .designPhoto
        ),
        BuiltinIconDefinition(
            id: "builtin-media-music",
            name: "无损音乐",
            filename: "media-music.png",
            group: "影音娱乐",
            startHex: "#f43f5e",
            endHex: "#9f1239",
            strokeHex: "#fff1f2",
            glyph: .mediaMusic
        ),
        BuiltinIconDefinition(
            id: "builtin-media-video",
            name: "流媒体影院",
            filename: "media-video.png",
            group: "影音娱乐",
            startHex: "#dc2626",
            endHex: "#4c1d95",
            strokeHex: "#fef2f2",
            glyph: .mediaVideo
        ),
        BuiltinIconDefinition(
            id: "builtin-media-podcast",
            name: "播客电台",
            filename: "media-podcast.png",
            group: "影音娱乐",
            startHex: "#a855f7",
            endHex: "#4c1d95",
            strokeHex: "#faf5ff",
            glyph: .mediaPodcast
        ),
        BuiltinIconDefinition(
            id: "builtin-media-game",
            name: "游戏空间",
            filename: "media-game.png",
            group: "影音娱乐",
            startHex: "#3b82f6",
            endHex: "#7e22ce",
            strokeHex: "#eff6ff",
            glyph: .mediaGame
        ),
        BuiltinIconDefinition(
            id: "builtin-tool-browser",
            name: "极速浏览器",
            filename: "tool-browser.png",
            group: "系统工具",
            startHex: "#0ea5e9",
            endHex: "#0369a1",
            strokeHex: "#f8fafc",
            glyph: .toolBrowser
        ),
        BuiltinIconDefinition(
            id: "builtin-tool-clipboard",
            name: "剪贴板效率",
            filename: "tool-clipboard.png",
            group: "系统工具",
            startHex: "#14b8a6",
            endHex: "#0f766e",
            strokeHex: "#f0fdfa",
            glyph: .toolClipboard
        ),
        BuiltinIconDefinition(
            id: "builtin-tool-archive",
            name: "压缩归档",
            filename: "tool-archive.png",
            group: "系统工具",
            startHex: "#ca8a04",
            endHex: "#854d0e",
            strokeHex: "#fefce8",
            glyph: .toolArchive
        ),
        BuiltinIconDefinition(
            id: "builtin-tool-clean",
            name: "系统清理",
            filename: "tool-clean.png",
            group: "系统工具",
            startHex: "#10b981",
            endHex: "#047857",
            strokeHex: "#ecfdf5",
            glyph: .toolClean
        ),
        BuiltinIconDefinition(
            id: "builtin-social-im",
            name: "即时通讯",
            filename: "social-im.png",
            group: "社交通讯",
            startHex: "#22c55e",
            endHex: "#15803d",
            strokeHex: "#f0fdf4",
            glyph: .socialIm
        ),
        BuiltinIconDefinition(
            id: "builtin-social-meeting",
            name: "视频会议",
            filename: "social-meeting.png",
            group: "社交通讯",
            startHex: "#2563eb",
            endHex: "#0284c7",
            strokeHex: "#eff6ff",
            glyph: .socialMeeting
        ),
        BuiltinIconDefinition(
            id: "builtin-social-rss",
            name: "资讯订阅",
            filename: "social-rss.png",
            group: "社交通讯",
            startHex: "#f97316",
            endHex: "#ea580c",
            strokeHex: "#fff7ed",
            glyph: .socialRss
        ),
        BuiltinIconDefinition(
            id: "builtin-social-globe",
            name: "社区星球",
            filename: "social-globe.png",
            group: "社交通讯",
            startHex: "#6366f1",
            endHex: "#ec4899",
            strokeHex: "#f5f3ff",
            glyph: .socialGlobe
        )
    ]

    public static let brandAppIconDefinition = BuiltinIconDefinition(
        id: "brand-app-icon",
        name: "NewIcon",
        filename: "AppIcon.png",
        group: "品牌",
        startHex: "#2563eb",
        endHex: "#0ea5e9",
        strokeHex: "#ffffff",
        glyph: .brandAppIcon
    )

    public static func bundledResourceURL(for filename: String) -> URL? {
        if let url = Bundle.module.url(forResource: filename, withExtension: nil, subdirectory: "Resources/BuiltinIcons") {
            return url
        }
        if let url = Bundle.main.url(forResource: filename, withExtension: nil, subdirectory: "BuiltinIcons") {
            return url
        }
        return nil
    }

    public static func imageData(for definition: BuiltinIconDefinition, pixelSize: Int = 512) -> Data {
        if let bundled = bundledResourceURL(for: definition.filename),
           let data = try? Data(contentsOf: bundled),
           !data.isEmpty {
            return data
        }
        return renderPNGData(for: definition, pixelSize: pixelSize)
    }

    public static func appIconPNGData(pixelSize: Int = 1024) -> Data {
        renderPNGData(for: brandAppIconDefinition, pixelSize: pixelSize)
    }

    public static func exportBuiltinAssets(to directory: URL, appIconOutputURL: URL? = nil, pixelSize: Int = 512) throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        for def in allDefinitions {
            let data = renderPNGData(for: def, pixelSize: pixelSize)
            try AtomicFileStore.writeDataAtomically(data, to: directory.appendingPathComponent(def.filename))
        }
        if let appIconOutputURL {
            let appData = appIconPNGData(pixelSize: 1024)
            try AtomicFileStore.writeDataAtomically(appData, to: appIconOutputURL)
        }
    }

    public static func renderPNGData(for def: BuiltinIconDefinition, pixelSize: Int = 512) -> Data {
        let size = max(64, pixelSize)
        guard let rep = NSBitmapImageRep(
            bitmapDataPlanes: nil,
            pixelsWide: size,
            pixelsHigh: size,
            bitsPerSample: 8,
            samplesPerPixel: 4,
            hasAlpha: true,
            isPlanar: false,
            colorSpaceName: .deviceRGB,
            bytesPerRow: 0,
            bitsPerPixel: 0
        ),
        let nsContext = NSGraphicsContext(bitmapImageRep: rep) else {
            return Data()
        }

        let cg = nsContext.cgContext
        let scale = CGFloat(size) / 96.0
        cg.saveGState()
        cg.translateBy(x: 0, y: CGFloat(size))
        cg.scaleBy(x: scale, y: -scale)

        let bounds = CGRect(x: 0, y: 0, width: 96, height: 96)
        let bgPath = CGPath(roundedRect: bounds, cornerWidth: 22, cornerHeight: 22, transform: nil)
        cg.addPath(bgPath)
        cg.clip()

        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let startColor = cgColor(fromHex: def.startHex)
        let endColor = cgColor(fromHex: def.endHex)
        let isLightBackground = (luminance(ofHex: def.startHex) + luminance(ofHex: def.endHex)) * 0.5 > 0.65

        let colors = [startColor, endColor] as CFArray
        if let gradient = CGGradient(colorsSpace: colorSpace, colors: colors, locations: [0.0, 1.0]) {
            cg.drawLinearGradient(
                gradient,
                start: CGPoint(x: 0, y: 0),
                end: CGPoint(x: 96, y: 96),
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
        }

        let radialHighlightColors = [
            CGColor(red: 1.0, green: 1.0, blue: 1.0, alpha: isLightBackground ? 0.55 : 0.28),
            CGColor(red: 1.0, green: 1.0, blue: 1.0, alpha: isLightBackground ? 0.14 : 0.08),
            CGColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.0)
        ] as CFArray
        if let radialHighlight = CGGradient(colorsSpace: colorSpace, colors: radialHighlightColors, locations: [0.0, 0.48, 1.0]) {
            cg.drawRadialGradient(
                radialHighlight,
                startCenter: CGPoint(x: 24, y: 18),
                startRadius: 2,
                endCenter: CGPoint(x: 34, y: 30),
                endRadius: 62,
                options: [.drawsAfterEndLocation]
            )
        }

        let bottomShadeColors = [
            CGColor(red: 0.0, green: 0.0, blue: 0.0, alpha: 0.0),
            CGColor(red: 0.0, green: 0.0, blue: 0.0, alpha: isLightBackground ? 0.06 : 0.18)
        ] as CFArray
        if let bottomShade = CGGradient(colorsSpace: colorSpace, colors: bottomShadeColors, locations: [0.0, 1.0]) {
            cg.drawLinearGradient(
                bottomShade,
                start: CGPoint(x: 48, y: 50),
                end: CGPoint(x: 48, y: 96),
                options: []
            )
        }

        let plateRect = CGRect(x: 13, y: 13, width: 70, height: 70)
        let platePath = CGPath(roundedRect: plateRect, cornerWidth: 17, cornerHeight: 17, transform: nil)
        cg.saveGState()
        cg.addPath(platePath)
        cg.setFillColor(
            isLightBackground
                ? CGColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.46)
                : CGColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.08)
        )
        cg.fillPath()
        cg.addPath(platePath)
        cg.setLineWidth(0.75)
        cg.setStrokeColor(
            isLightBackground
                ? CGColor(red: 0.06, green: 0.09, blue: 0.16, alpha: 0.08)
                : CGColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.12)
        )
        cg.strokePath()
        cg.restoreGState()

        let strokeBase = cgColor(fromHex: def.strokeHex)
        cg.saveGState()
        let shadowColor = isLightBackground
            ? CGColor(red: 0.06, green: 0.09, blue: 0.16, alpha: 0.16)
            : CGColor(red: 0.0, green: 0.0, blue: 0.0, alpha: 0.34)
        cg.setShadow(offset: CGSize(width: 0, height: -2.0 * scale), blur: 3.6 * scale, color: shadowColor)
        cg.beginTransparencyLayer(auxiliaryInfo: nil)
        cg.setStrokeColor(strokeBase)
        cg.setFillColor(strokeBase)
        cg.setLineWidth(def.glyph == .brandAppIcon ? 6.0 : 4.2)
        cg.setLineCap(.round)
        cg.setLineJoin(.round)
        drawGlyph(def.glyph, in: cg, strokeHex: def.strokeHex)
        cg.endTransparencyLayer()
        cg.restoreGState()

        if isLightBackground {
            let outerHairline = CGPath(
                roundedRect: CGRect(x: 0.5, y: 0.5, width: 95, height: 95),
                cornerWidth: 21.5,
                cornerHeight: 21.5,
                transform: nil
            )
            cg.addPath(outerHairline)
            cg.setLineWidth(1.0)
            cg.setStrokeColor(CGColor(red: 0.06, green: 0.09, blue: 0.16, alpha: 0.14))
            cg.strokePath()
        }

        let rimPath = CGPath(
            roundedRect: CGRect(x: 0.8, y: 0.8, width: 94.4, height: 94.4),
            cornerWidth: 21.2,
            cornerHeight: 21.2,
            transform: nil
        )
        cg.addPath(rimPath)
        cg.setLineWidth(1.2)
        cg.setStrokeColor(CGColor(red: 1.0, green: 1.0, blue: 1.0, alpha: isLightBackground ? 0.68 : 0.22))
        cg.strokePath()

        cg.restoreGState()

        return rep.representation(using: .png, properties: [:]) ?? Data()
    }

    private static func drawGlyph(_ glyph: BuiltinIconDefinition.BuiltinGlyph, in cg: CGContext, strokeHex: String) {
        let accent = cgColor(fromHex: strokeHex)
        let accentSoft = cgColor(fromHex: strokeHex, alpha: 0.16)
        let accentMid = cgColor(fromHex: strokeHex, alpha: 0.55)

        switch glyph {
        case .fallback:
            cg.addPath(CGPath(roundedRect: CGRect(x: 24, y: 24, width: 48, height: 48), cornerWidth: 14, cornerHeight: 14, transform: nil))
            cg.strokePath()
            cg.strokeEllipse(in: CGRect(x: 38, y: 38, width: 20, height: 20))
        case .midnight:
            cg.addPath(CGPath(roundedRect: CGRect(x: 24, y: 24, width: 48, height: 48), cornerWidth: 12, cornerHeight: 12, transform: nil))
            cg.strokePath()
            cg.move(to: CGPoint(x: 36, y: 48))
            cg.addLine(to: CGPoint(x: 60, y: 48))
            cg.strokePath()
        case .ocean:
            cg.strokeEllipse(in: CGRect(x: 26, y: 26, width: 44, height: 44))
            cg.move(to: CGPoint(x: 36, y: 52))
            cg.addLine(to: CGPoint(x: 44, y: 42))
            cg.addLine(to: CGPoint(x: 52, y: 50))
            cg.addLine(to: CGPoint(x: 60, y: 38))
            cg.strokePath()
        case .slate:
            cg.addLines(between: [
                CGPoint(x: 48, y: 22), CGPoint(x: 72, y: 36), CGPoint(x: 72, y: 60),
                CGPoint(x: 48, y: 74), CGPoint(x: 24, y: 60), CGPoint(x: 24, y: 36)
            ])
            cg.closePath()
            cg.strokePath()
        case .amber:
            cg.strokeEllipse(in: CGRect(x: 28, y: 28, width: 40, height: 40))
            cg.setFillColor(accent)
            cg.fillEllipse(in: CGRect(x: 42, y: 42, width: 12, height: 12))
        case .jade:
            cg.addPath(CGPath(roundedRect: CGRect(x: 26, y: 26, width: 44, height: 44), cornerWidth: 10, cornerHeight: 10, transform: nil))
            cg.strokePath()
            cg.strokeEllipse(in: CGRect(x: 38, y: 38, width: 20, height: 20))
        case .indigo:
            cg.addLines(between: [
                CGPoint(x: 48, y: 20), CGPoint(x: 74, y: 48), CGPoint(x: 48, y: 76), CGPoint(x: 22, y: 48)
            ])
            cg.closePath()
            cg.strokePath()
        case .crimson:
            cg.move(to: CGPoint(x: 30, y: 34))
            cg.addLine(to: CGPoint(x: 66, y: 34))
            cg.move(to: CGPoint(x: 30, y: 48))
            cg.addLine(to: CGPoint(x: 54, y: 48))
            cg.move(to: CGPoint(x: 30, y: 62))
            cg.addLine(to: CGPoint(x: 66, y: 62))
            cg.strokePath()
        case .paper:
            cg.addPath(CGPath(roundedRect: CGRect(x: 26, y: 26, width: 44, height: 44), cornerWidth: 12, cornerHeight: 12, transform: nil))
            cg.strokePath()
            cg.move(to: CGPoint(x: 38, y: 40))
            cg.addLine(to: CGPoint(x: 58, y: 40))
            cg.move(to: CGPoint(x: 38, y: 52))
            cg.addLine(to: CGPoint(x: 52, y: 52))
            cg.strokePath()
        case .auroraBlue:
            cg.move(to: CGPoint(x: 22, y: 60))
            cg.addQuadCurve(to: CGPoint(x: 74, y: 60), control: CGPoint(x: 48, y: 34))
            cg.strokePath()
            cg.strokeEllipse(in: CGRect(x: 42, y: 30, width: 12, height: 12))
        case .terracotta:
            cg.addPath(CGPath(roundedRect: CGRect(x: 28, y: 28, width: 40, height: 40), cornerWidth: 8, cornerHeight: 8, transform: nil))
            cg.strokePath()
            cg.move(to: CGPoint(x: 38, y: 48))
            cg.addLine(to: CGPoint(x: 58, y: 48))
            cg.strokePath()
        case .aiSpark:
            drawFourPointStar(in: cg, center: CGPoint(x: 46, y: 50), outer: 24, inner: 7, fill: true)
            drawFourPointStar(in: cg, center: CGPoint(x: 69, y: 28), outer: 9, inner: 2.5, fill: true)
            cg.fillEllipse(in: CGRect(x: 24, y: 24, width: 6, height: 6))
        case .aiNeural:
            let leftNodes = [CGPoint(x: 26, y: 30), CGPoint(x: 26, y: 66)]
            let midNodes = [CGPoint(x: 48, y: 24), CGPoint(x: 48, y: 48), CGPoint(x: 48, y: 72)]
            let rightNodes = [CGPoint(x: 70, y: 48)]
            cg.setLineWidth(3.0)
            for l in leftNodes {
                for m in midNodes {
                    cg.move(to: l)
                    cg.addLine(to: m)
                }
            }
            for m in midNodes {
                for r in rightNodes {
                    cg.move(to: m)
                    cg.addLine(to: r)
                }
            }
            cg.strokePath()
            for node in leftNodes + midNodes + rightNodes {
                cg.fillEllipse(in: CGRect(x: node.x - 5.5, y: node.y - 5.5, width: 11, height: 11))
            }
        case .aiBot:
            cg.move(to: CGPoint(x: 48, y: 22))
            cg.addLine(to: CGPoint(x: 48, y: 32))
            cg.strokePath()
            cg.fillEllipse(in: CGRect(x: 43, y: 17, width: 10, height: 10))
            cg.addPath(CGPath(roundedRect: CGRect(x: 22, y: 32, width: 52, height: 38), cornerWidth: 14, cornerHeight: 14, transform: nil))
            cg.strokePath()
            cg.fillEllipse(in: CGRect(x: 34, y: 46, width: 8, height: 8))
            cg.fillEllipse(in: CGRect(x: 54, y: 46, width: 8, height: 8))
            cg.move(to: CGPoint(x: 42, y: 60))
            cg.addLine(to: CGPoint(x: 54, y: 60))
            cg.strokePath()
        case .aiCube:
            let top = CGPoint(x: 48, y: 20)
            let rt = CGPoint(x: 72, y: 34)
            let rb = CGPoint(x: 72, y: 62)
            let bot = CGPoint(x: 48, y: 76)
            let lb = CGPoint(x: 24, y: 62)
            let lt = CGPoint(x: 24, y: 34)
            let center = CGPoint(x: 48, y: 48)
            cg.addLines(between: [top, rt, rb, bot, lb, lt])
            cg.closePath()
            cg.strokePath()
            cg.move(to: lt)
            cg.addLine(to: center)
            cg.addLine(to: rt)
            cg.move(to: center)
            cg.addLine(to: bot)
            cg.strokePath()
            cg.fillEllipse(in: CGRect(x: 43, y: 43, width: 10, height: 10))
        case .aiAgent:
            cg.saveGState()
            cg.translateBy(x: 48, y: 48)
            cg.rotate(by: -.pi / 6.0)
            cg.setLineWidth(3.2)
            cg.setStrokeColor(accentMid)
            cg.strokeEllipse(in: CGRect(x: -29, y: -12, width: 58, height: 24))
            let orbitAngles: [CGFloat] = [0.22, 2.38, 4.35]
            cg.setFillColor(accent)
            for angle in orbitAngles {
                let px = cos(angle) * 29.0
                let py = sin(angle) * 12.0
                cg.fillEllipse(in: CGRect(x: px - 4.4, y: py - 4.4, width: 8.8, height: 8.8))
            }
            cg.restoreGState()
            cg.setLineWidth(2.6)
            cg.setStrokeColor(accentMid)
            cg.strokeEllipse(in: CGRect(x: 34, y: 34, width: 28, height: 28))
            cg.setFillColor(accent)
            cg.fillEllipse(in: CGRect(x: 40, y: 40, width: 16, height: 16))
        case .aiPrompt:
            let frame = CGPath(roundedRect: CGRect(x: 20, y: 22, width: 56, height: 52), cornerWidth: 12, cornerHeight: 12, transform: nil)
            cg.setFillColor(accentSoft)
            cg.addPath(frame)
            cg.fillPath()
            cg.setStrokeColor(accent)
            cg.setLineWidth(3.8)
            cg.addPath(frame)
            cg.strokePath()
            cg.setLineWidth(4.8)
            cg.move(to: CGPoint(x: 32, y: 61))
            cg.addLine(to: CGPoint(x: 56, y: 37))
            cg.strokePath()
            cg.setFillColor(accent)
            drawFourPointStar(in: cg, center: CGPoint(x: 61, y: 32), outer: 9.5, inner: 3.0, fill: true)
            drawFourPointStar(in: cg, center: CGPoint(x: 37, y: 36), outer: 5.5, inner: 1.8, fill: true)
            cg.fillEllipse(in: CGRect(x: 58, y: 54, width: 5.2, height: 5.2))
        case .aiVision:
            cg.setLineWidth(4.0)
            cg.setStrokeColor(accent)
            cg.move(to: CGPoint(x: 16, y: 48))
            cg.addQuadCurve(to: CGPoint(x: 80, y: 48), control: CGPoint(x: 48, y: 17))
            cg.addQuadCurve(to: CGPoint(x: 16, y: 48), control: CGPoint(x: 48, y: 79))
            cg.closePath()
            cg.setFillColor(accentSoft)
            cg.drawPath(using: .fillStroke)
            cg.setLineWidth(3.4)
            cg.strokeEllipse(in: CGRect(x: 33, y: 33, width: 30, height: 30))
            cg.setFillColor(accent)
            drawFourPointStar(in: cg, center: CGPoint(x: 48, y: 48), outer: 10.5, inner: 3.4, fill: true)
        case .aiVoice:
            cg.setLineWidth(2.8)
            cg.setStrokeColor(accentMid)
            cg.strokeEllipse(in: CGRect(x: 18, y: 18, width: 60, height: 60))
            cg.setLineWidth(1.6)
            cg.setStrokeColor(cgColor(fromHex: strokeHex, alpha: 0.28))
            cg.strokeEllipse(in: CGRect(x: 24, y: 24, width: 48, height: 48))
            cg.setStrokeColor(accent)
            cg.setLineWidth(4.8)
            let bars: [(CGFloat, CGFloat)] = [
                (32, 14),
                (40, 26),
                (48, 38),
                (56, 26),
                (64, 14)
            ]
            for (x, h) in bars {
                cg.move(to: CGPoint(x: x, y: 48 - h * 0.5))
                cg.addLine(to: CGPoint(x: x, y: 48 + h * 0.5))
            }
            cg.strokePath()
        case .officeDoc:
            cg.move(to: CGPoint(x: 28, y: 20))
            cg.addLine(to: CGPoint(x: 56, y: 20))
            cg.addLine(to: CGPoint(x: 68, y: 32))
            cg.addLine(to: CGPoint(x: 68, y: 76))
            cg.addLine(to: CGPoint(x: 28, y: 76))
            cg.closePath()
            cg.strokePath()
            cg.move(to: CGPoint(x: 56, y: 20))
            cg.addLine(to: CGPoint(x: 56, y: 32))
            cg.addLine(to: CGPoint(x: 68, y: 32))
            cg.move(to: CGPoint(x: 36, y: 46))
            cg.addLine(to: CGPoint(x: 60, y: 46))
            cg.move(to: CGPoint(x: 36, y: 56))
            cg.addLine(to: CGPoint(x: 60, y: 56))
            cg.move(to: CGPoint(x: 36, y: 66))
            cg.addLine(to: CGPoint(x: 50, y: 66))
            cg.strokePath()
        case .officeChat:
            cg.addPath(CGPath(roundedRect: CGRect(x: 20, y: 26, width: 56, height: 38), cornerWidth: 16, cornerHeight: 16, transform: nil))
            cg.strokePath()
            cg.move(to: CGPoint(x: 34, y: 64))
            cg.addLine(to: CGPoint(x: 26, y: 74))
            cg.addLine(to: CGPoint(x: 44, y: 64))
            cg.strokePath()
            cg.fillEllipse(in: CGRect(x: 33, y: 42, width: 6, height: 6))
            cg.fillEllipse(in: CGRect(x: 45, y: 42, width: 6, height: 6))
            cg.fillEllipse(in: CGRect(x: 57, y: 42, width: 6, height: 6))
        case .officeMail:
            cg.addPath(CGPath(roundedRect: CGRect(x: 20, y: 28, width: 56, height: 40), cornerWidth: 8, cornerHeight: 8, transform: nil))
            cg.strokePath()
            cg.move(to: CGPoint(x: 23, y: 33))
            cg.addLine(to: CGPoint(x: 48, y: 52))
            cg.addLine(to: CGPoint(x: 73, y: 33))
            cg.strokePath()
            cg.fillEllipse(in: CGRect(x: 68, y: 21, width: 10, height: 10))
        case .officeSheet:
            cg.addPath(CGPath(roundedRect: CGRect(x: 22, y: 22, width: 52, height: 52), cornerWidth: 9, cornerHeight: 9, transform: nil))
            cg.strokePath()
            cg.setLineWidth(3.2)
            cg.move(to: CGPoint(x: 22, y: 40))
            cg.addLine(to: CGPoint(x: 74, y: 40))
            cg.move(to: CGPoint(x: 22, y: 57))
            cg.addLine(to: CGPoint(x: 74, y: 57))
            cg.move(to: CGPoint(x: 40, y: 22))
            cg.addLine(to: CGPoint(x: 40, y: 74))
            cg.strokePath()
        case .officeCalendar:
            let cardRect = CGRect(x: 20, y: 26, width: 56, height: 50)
            let cardPath = CGPath(roundedRect: cardRect, cornerWidth: 10, cornerHeight: 10, transform: nil)
            cg.saveGState()
            cg.addPath(cardPath)
            cg.clip()
            cg.setFillColor(accentSoft)
            cg.fill(cardRect)
            cg.setFillColor(accent)
            cg.fill(CGRect(x: 20, y: 26, width: 56, height: 14))
            cg.restoreGState()
            cg.setStrokeColor(accent)
            cg.setLineWidth(3.8)
            cg.addPath(cardPath)
            cg.strokePath()
            cg.setLineWidth(4.4)
            cg.move(to: CGPoint(x: 34, y: 19))
            cg.addLine(to: CGPoint(x: 34, y: 29))
            cg.move(to: CGPoint(x: 62, y: 19))
            cg.addLine(to: CGPoint(x: 62, y: 29))
            cg.strokePath()
            cg.setFillColor(accent)
            for row in 0..<2 {
                for col in 0..<3 {
                    let cx = 33.5 + CGFloat(col) * 14.5
                    let cy = 51.5 + CGFloat(row) * 12.5
                    cg.fillEllipse(in: CGRect(x: cx - 3.3, y: cy - 3.3, width: 6.6, height: 6.6))
                }
            }
        case .officeNotes:
            let notePath = CGPath(roundedRect: CGRect(x: 20, y: 20, width: 46, height: 56), cornerWidth: 9, cornerHeight: 9, transform: nil)
            cg.setFillColor(accentSoft)
            cg.addPath(notePath)
            cg.fillPath()
            cg.setStrokeColor(accent)
            cg.setLineWidth(3.8)
            cg.addPath(notePath)
            cg.strokePath()
            cg.setLineWidth(3.4)
            cg.move(to: CGPoint(x: 30, y: 36))
            cg.addLine(to: CGPoint(x: 52, y: 36))
            cg.move(to: CGPoint(x: 30, y: 48))
            cg.addLine(to: CGPoint(x: 47, y: 48))
            cg.move(to: CGPoint(x: 30, y: 60))
            cg.addLine(to: CGPoint(x: 40, y: 60))
            cg.strokePath()
            cg.saveGState()
            cg.translateBy(x: 60, y: 50)
            cg.rotate(by: .pi / 4.0)
            cg.setBlendMode(.clear)
            cg.addLines(between: [
                CGPoint(x: 0, y: 21),
                CGPoint(x: -11, y: -3),
                CGPoint(x: -7, y: -21),
                CGPoint(x: 7, y: -21),
                CGPoint(x: 11, y: -3)
            ])
            cg.closePath()
            cg.fillPath()
            cg.setBlendMode(.normal)
            cg.setFillColor(accent)
            cg.addLines(between: [
                CGPoint(x: 0, y: 17),
                CGPoint(x: -8, y: -3),
                CGPoint(x: -5, y: -18),
                CGPoint(x: 5, y: -18),
                CGPoint(x: 8, y: -3)
            ])
            cg.closePath()
            cg.fillPath()
            cg.setBlendMode(.clear)
            cg.setLineWidth(2.2)
            cg.move(to: CGPoint(x: 0, y: 16))
            cg.addLine(to: CGPoint(x: 0, y: 2))
            cg.strokePath()
            cg.fillEllipse(in: CGRect(x: -2.4, y: -2.4, width: 4.8, height: 4.8))
            cg.restoreGState()
        case .officeSlides:
            let screen = CGPath(roundedRect: CGRect(x: 20, y: 23, width: 56, height: 38), cornerWidth: 7, cornerHeight: 7, transform: nil)
            cg.setFillColor(accentSoft)
            cg.addPath(screen)
            cg.fillPath()
            cg.setStrokeColor(accent)
            cg.setLineWidth(3.8)
            cg.addPath(screen)
            cg.strokePath()
            cg.setLineWidth(4.4)
            cg.move(to: CGPoint(x: 16, y: 23))
            cg.addLine(to: CGPoint(x: 80, y: 23))
            cg.strokePath()
            cg.setLineWidth(3.8)
            cg.move(to: CGPoint(x: 48, y: 61))
            cg.addLine(to: CGPoint(x: 48, y: 71))
            cg.move(to: CGPoint(x: 48, y: 65))
            cg.addLine(to: CGPoint(x: 33, y: 76))
            cg.move(to: CGPoint(x: 48, y: 65))
            cg.addLine(to: CGPoint(x: 63, y: 76))
            cg.strokePath()
            cg.setFillColor(accent)
            cg.addPath(CGPath(roundedRect: CGRect(x: 31, y: 42, width: 7, height: 12), cornerWidth: 2, cornerHeight: 2, transform: nil))
            cg.addPath(CGPath(roundedRect: CGRect(x: 44.5, y: 36, width: 7, height: 18), cornerWidth: 2, cornerHeight: 2, transform: nil))
            cg.addPath(CGPath(roundedRect: CGRect(x: 58, y: 30, width: 7, height: 24), cornerWidth: 2, cornerHeight: 2, transform: nil))
            cg.fillPath()
        case .officeMindmap:
            cg.setStrokeColor(accentMid)
            cg.setLineWidth(3.4)
            let targets: [CGFloat] = [25, 48, 71]
            for ty in targets {
                cg.move(to: CGPoint(x: 35, y: 48))
                cg.addCurve(
                    to: CGPoint(x: 60, y: ty),
                    control1: CGPoint(x: 49, y: 48),
                    control2: CGPoint(x: 46, y: ty)
                )
            }
            cg.strokePath()
            cg.setFillColor(accent)
            cg.addPath(CGPath(roundedRect: CGRect(x: 16, y: 40, width: 20, height: 16), cornerWidth: 6, cornerHeight: 6, transform: nil))
            cg.fillPath()
            cg.setStrokeColor(accent)
            cg.setLineWidth(3.2)
            for ty in targets {
                let rect = CGRect(x: 60, y: ty - 6, width: 19, height: 12)
                let path = CGPath(roundedRect: rect, cornerWidth: 5, cornerHeight: 5, transform: nil)
                cg.setFillColor(accentSoft)
                cg.addPath(path)
                cg.fillPath()
                cg.addPath(path)
                cg.strokePath()
            }
        case .devTerminal:
            cg.addPath(CGPath(roundedRect: CGRect(x: 18, y: 22, width: 60, height: 52), cornerWidth: 10, cornerHeight: 10, transform: nil))
            cg.strokePath()
            cg.move(to: CGPoint(x: 30, y: 39))
            cg.addLine(to: CGPoint(x: 43, y: 50))
            cg.addLine(to: CGPoint(x: 30, y: 61))
            cg.move(to: CGPoint(x: 49, y: 61))
            cg.addLine(to: CGPoint(x: 66, y: 61))
            cg.strokePath()
        case .devCode:
            cg.move(to: CGPoint(x: 34, y: 33))
            cg.addLine(to: CGPoint(x: 20, y: 48))
            cg.addLine(to: CGPoint(x: 34, y: 63))
            cg.move(to: CGPoint(x: 62, y: 33))
            cg.addLine(to: CGPoint(x: 76, y: 48))
            cg.addLine(to: CGPoint(x: 62, y: 63))
            cg.move(to: CGPoint(x: 53, y: 28))
            cg.addLine(to: CGPoint(x: 43, y: 68))
            cg.strokePath()
        case .devGit:
            cg.move(to: CGPoint(x: 32, y: 30))
            cg.addLine(to: CGPoint(x: 32, y: 66))
            cg.move(to: CGPoint(x: 32, y: 66))
            cg.addCurve(to: CGPoint(x: 64, y: 34), control1: CGPoint(x: 32, y: 48), control2: CGPoint(x: 64, y: 52))
            cg.strokePath()
            cg.fillEllipse(in: CGRect(x: 25, y: 21, width: 14, height: 14))
            cg.fillEllipse(in: CGRect(x: 25, y: 61, width: 14, height: 14))
            cg.fillEllipse(in: CGRect(x: 57, y: 25, width: 14, height: 14))
        case .devDb:
            cg.strokeEllipse(in: CGRect(x: 24, y: 22, width: 48, height: 16))
            cg.move(to: CGPoint(x: 24, y: 30))
            cg.addLine(to: CGPoint(x: 24, y: 66))
            cg.move(to: CGPoint(x: 72, y: 30))
            cg.addLine(to: CGPoint(x: 72, y: 66))
            cg.strokePath()
            cg.addEllipse(in: CGRect(x: 24, y: 40, width: 48, height: 16))
            cg.strokePath()
            cg.addEllipse(in: CGRect(x: 24, y: 58, width: 48, height: 16))
            cg.strokePath()
        case .devApi:
            cg.setStrokeColor(accent)
            cg.setLineWidth(4.0)
            cg.move(to: CGPoint(x: 33, y: 25))
            cg.addQuadCurve(to: CGPoint(x: 26, y: 33), control: CGPoint(x: 26, y: 25))
            cg.addLine(to: CGPoint(x: 26, y: 41))
            cg.addQuadCurve(to: CGPoint(x: 19, y: 48), control: CGPoint(x: 26, y: 48))
            cg.addQuadCurve(to: CGPoint(x: 26, y: 55), control: CGPoint(x: 26, y: 48))
            cg.addLine(to: CGPoint(x: 26, y: 63))
            cg.addQuadCurve(to: CGPoint(x: 33, y: 71), control: CGPoint(x: 26, y: 71))
            cg.move(to: CGPoint(x: 63, y: 25))
            cg.addQuadCurve(to: CGPoint(x: 70, y: 33), control: CGPoint(x: 70, y: 25))
            cg.addLine(to: CGPoint(x: 70, y: 41))
            cg.addQuadCurve(to: CGPoint(x: 77, y: 48), control: CGPoint(x: 70, y: 48))
            cg.addQuadCurve(to: CGPoint(x: 70, y: 55), control: CGPoint(x: 70, y: 48))
            cg.addLine(to: CGPoint(x: 70, y: 63))
            cg.addQuadCurve(to: CGPoint(x: 63, y: 71), control: CGPoint(x: 70, y: 71))
            cg.strokePath()
            cg.setFillColor(accent)
            cg.addLines(between: [
                CGPoint(x: 52, y: 26),
                CGPoint(x: 38, y: 51),
                CGPoint(x: 47, y: 51),
                CGPoint(x: 43, y: 70),
                CGPoint(x: 58, y: 45),
                CGPoint(x: 49, y: 45)
            ])
            cg.closePath()
            cg.fillPath()
        case .devDocker:
            cg.setFillColor(accent)
            for row in 0..<2 {
                for col in 0..<3 {
                    let x = 23.0 + CGFloat(col) * 17.5
                    let y = 30.0 + CGFloat(row) * 14.5
                    cg.addPath(CGPath(roundedRect: CGRect(x: x, y: y, width: 14, height: 11), cornerWidth: 2.5, cornerHeight: 2.5, transform: nil))
                }
            }
            cg.fillPath()
            cg.setStrokeColor(accent)
            cg.setLineWidth(4.2)
            cg.move(to: CGPoint(x: 16, y: 62))
            cg.addLine(to: CGPoint(x: 80, y: 62))
            cg.move(to: CGPoint(x: 19, y: 62))
            cg.addLine(to: CGPoint(x: 24, y: 70))
            cg.addLine(to: CGPoint(x: 72, y: 70))
            cg.addLine(to: CGPoint(x: 77, y: 62))
            cg.strokePath()
        case .devBug:
            cg.setStrokeColor(accent)
            cg.setLineWidth(4.0)
            cg.strokeEllipse(in: CGRect(x: 27, y: 27, width: 42, height: 42))
            cg.setLineWidth(2.0)
            cg.setStrokeColor(accentMid)
            cg.strokeEllipse(in: CGRect(x: 37, y: 37, width: 22, height: 22))
            cg.setStrokeColor(accent)
            cg.setLineWidth(3.8)
            cg.move(to: CGPoint(x: 48, y: 17))
            cg.addLine(to: CGPoint(x: 48, y: 33))
            cg.move(to: CGPoint(x: 48, y: 63))
            cg.addLine(to: CGPoint(x: 48, y: 79))
            cg.move(to: CGPoint(x: 17, y: 48))
            cg.addLine(to: CGPoint(x: 33, y: 48))
            cg.move(to: CGPoint(x: 63, y: 48))
            cg.addLine(to: CGPoint(x: 79, y: 48))
            cg.strokePath()
            cg.setFillColor(accent)
            cg.fillEllipse(in: CGRect(x: 42.5, y: 42.5, width: 11, height: 11))
        case .devPackage:
            let top = CGPoint(x: 48, y: 20)
            let rt = CGPoint(x: 74, y: 34)
            let rb = CGPoint(x: 74, y: 62)
            let bot = CGPoint(x: 48, y: 76)
            let lb = CGPoint(x: 22, y: 62)
            let lt = CGPoint(x: 22, y: 34)
            let mid = CGPoint(x: 48, y: 48)
            cg.setFillColor(accentSoft)
            cg.addLines(between: [top, rt, mid, lt])
            cg.closePath()
            cg.fillPath()
            cg.setStrokeColor(accent)
            cg.setLineWidth(3.8)
            cg.addLines(between: [top, rt, rb, bot, lb, lt])
            cg.closePath()
            cg.strokePath()
            cg.move(to: lt)
            cg.addLine(to: mid)
            cg.addLine(to: rt)
            cg.move(to: mid)
            cg.addLine(to: bot)
            cg.strokePath()
            cg.setLineWidth(3.6)
            cg.move(to: CGPoint(x: 35, y: 27))
            cg.addLine(to: CGPoint(x: 61, y: 41))
            cg.addLine(to: CGPoint(x: 61, y: 52))
            cg.strokePath()
        case .devRocket:
            cg.saveGState()
            cg.translateBy(x: 48, y: 49)
            cg.rotate(by: .pi / 4.0)
            cg.setFillColor(accentSoft)
            cg.move(to: CGPoint(x: 0, y: -27))
            cg.addQuadCurve(to: CGPoint(x: 11, y: 9), control: CGPoint(x: 14, y: -11))
            cg.addLine(to: CGPoint(x: -11, y: 9))
            cg.addQuadCurve(to: CGPoint(x: 0, y: -27), control: CGPoint(x: -14, y: -11))
            cg.closePath()
            cg.setStrokeColor(accent)
            cg.setLineWidth(3.6)
            cg.drawPath(using: .fillStroke)
            cg.move(to: CGPoint(x: -11, y: -2))
            cg.addLine(to: CGPoint(x: -19, y: 12))
            cg.addLine(to: CGPoint(x: -10, y: 9))
            cg.move(to: CGPoint(x: 11, y: -2))
            cg.addLine(to: CGPoint(x: 19, y: 12))
            cg.addLine(to: CGPoint(x: 10, y: 9))
            cg.strokePath()
            cg.setLineWidth(3.2)
            cg.strokeEllipse(in: CGRect(x: -5, y: -12, width: 10, height: 10))
            cg.setFillColor(accent)
            cg.addLines(between: [
                CGPoint(x: -5.5, y: 13),
                CGPoint(x: 0, y: 27),
                CGPoint(x: 5.5, y: 13)
            ])
            cg.closePath()
            cg.fillPath()
            cg.restoreGState()
        case .opsServer:
            cg.addPath(CGPath(roundedRect: CGRect(x: 20, y: 24, width: 56, height: 20), cornerWidth: 6, cornerHeight: 6, transform: nil))
            cg.strokePath()
            cg.addPath(CGPath(roundedRect: CGRect(x: 20, y: 52, width: 56, height: 20), cornerWidth: 6, cornerHeight: 6, transform: nil))
            cg.strokePath()
            cg.setFillColor(cgColor(fromHex: "#4ade80"))
            cg.fillEllipse(in: CGRect(x: 29, y: 31, width: 6, height: 6))
            cg.fillEllipse(in: CGRect(x: 29, y: 59, width: 6, height: 6))
            cg.setStrokeColor(accent)
            cg.move(to: CGPoint(x: 42, y: 34))
            cg.addLine(to: CGPoint(x: 66, y: 34))
            cg.move(to: CGPoint(x: 42, y: 62))
            cg.addLine(to: CGPoint(x: 66, y: 62))
            cg.strokePath()
        case .opsNetwork:
            cg.strokeEllipse(in: CGRect(x: 22, y: 22, width: 52, height: 52))
            cg.setLineWidth(3.4)
            cg.strokeEllipse(in: CGRect(x: 34, y: 22, width: 28, height: 52))
            cg.move(to: CGPoint(x: 22, y: 48))
            cg.addLine(to: CGPoint(x: 74, y: 48))
            cg.move(to: CGPoint(x: 26, y: 34))
            cg.addLine(to: CGPoint(x: 70, y: 34))
            cg.move(to: CGPoint(x: 26, y: 62))
            cg.addLine(to: CGPoint(x: 70, y: 62))
            cg.strokePath()
        case .opsShield:
            cg.move(to: CGPoint(x: 48, y: 20))
            cg.addLine(to: CGPoint(x: 72, y: 30))
            cg.addLine(to: CGPoint(x: 70, y: 50))
            cg.addQuadCurve(to: CGPoint(x: 48, y: 76), control: CGPoint(x: 66, y: 68))
            cg.addQuadCurve(to: CGPoint(x: 26, y: 50), control: CGPoint(x: 30, y: 68))
            cg.addLine(to: CGPoint(x: 24, y: 30))
            cg.closePath()
            cg.strokePath()
            cg.fillEllipse(in: CGRect(x: 43, y: 40, width: 10, height: 10))
            cg.move(to: CGPoint(x: 48, y: 48))
            cg.addLine(to: CGPoint(x: 48, y: 58))
            cg.strokePath()
        case .opsMonitor:
            cg.addPath(CGPath(roundedRect: CGRect(x: 18, y: 24, width: 60, height: 48), cornerWidth: 10, cornerHeight: 10, transform: nil))
            cg.strokePath()
            cg.move(to: CGPoint(x: 25, y: 50))
            cg.addLine(to: CGPoint(x: 35, y: 50))
            cg.addLine(to: CGPoint(x: 42, y: 35))
            cg.addLine(to: CGPoint(x: 50, y: 62))
            cg.addLine(to: CGPoint(x: 57, y: 46))
            cg.addLine(to: CGPoint(x: 62, y: 50))
            cg.addLine(to: CGPoint(x: 71, y: 50))
            cg.strokePath()
        case .opsCloud:
            cg.move(to: CGPoint(x: 29, y: 60))
            cg.addCurve(to: CGPoint(x: 29, y: 38), control1: CGPoint(x: 16, y: 60), control2: CGPoint(x: 16, y: 38))
            cg.addCurve(to: CGPoint(x: 58, y: 32), control1: CGPoint(x: 31, y: 20), control2: CGPoint(x: 55, y: 20))
            cg.addCurve(to: CGPoint(x: 68, y: 60), control1: CGPoint(x: 77, y: 32), control2: CGPoint(x: 81, y: 60))
            cg.closePath()
            cg.setFillColor(accentSoft)
            cg.setStrokeColor(accent)
            cg.setLineWidth(3.8)
            cg.drawPath(using: .fillStroke)
            cg.saveGState()
            cg.setBlendMode(.clear)
            cg.fill(CGRect(x: 35, y: 54, width: 26, height: 12))
            cg.restoreGState()
            cg.setStrokeColor(accent)
            cg.setLineWidth(3.6)
            cg.move(to: CGPoint(x: 42, y: 69))
            cg.addLine(to: CGPoint(x: 42, y: 47))
            cg.move(to: CGPoint(x: 37, y: 52))
            cg.addLine(to: CGPoint(x: 42, y: 46))
            cg.addLine(to: CGPoint(x: 47, y: 52))
            cg.move(to: CGPoint(x: 54, y: 46))
            cg.addLine(to: CGPoint(x: 54, y: 68))
            cg.move(to: CGPoint(x: 49, y: 63))
            cg.addLine(to: CGPoint(x: 54, y: 69))
            cg.addLine(to: CGPoint(x: 59, y: 63))
            cg.strokePath()
        case .opsK8s:
            cg.setStrokeColor(accent)
            cg.setLineWidth(4.0)
            cg.strokeEllipse(in: CGRect(x: 27, y: 27, width: 42, height: 42))
            cg.setLineWidth(3.2)
            cg.strokeEllipse(in: CGRect(x: 40, y: 40, width: 16, height: 16))
            cg.setLineWidth(3.8)
            for idx in 0..<7 {
                let angle = CGFloat(idx) * (2.0 * .pi / 7.0) - (.pi / 2.0)
                let start = CGPoint(x: 48 + cos(angle) * 8.0, y: 48 + sin(angle) * 8.0)
                let end = CGPoint(x: 48 + cos(angle) * 29.0, y: 48 + sin(angle) * 29.0)
                cg.move(to: start)
                cg.addLine(to: end)
            }
            cg.strokePath()
            cg.setFillColor(accent)
            cg.fillEllipse(in: CGRect(x: 44.5, y: 44.5, width: 7, height: 7))
        case .opsLog:
            cg.setStrokeColor(accentMid)
            cg.setLineWidth(4.0)
            cg.move(to: CGPoint(x: 20, y: 28))
            cg.addLine(to: CGPoint(x: 58, y: 28))
            cg.move(to: CGPoint(x: 20, y: 40))
            cg.addLine(to: CGPoint(x: 44, y: 40))
            cg.move(to: CGPoint(x: 20, y: 52))
            cg.addLine(to: CGPoint(x: 37, y: 52))
            cg.move(to: CGPoint(x: 20, y: 64))
            cg.addLine(to: CGPoint(x: 39, y: 64))
            cg.strokePath()
            cg.saveGState()
            cg.setBlendMode(.clear)
            cg.fillEllipse(in: CGRect(x: 39, y: 37, width: 32, height: 32))
            cg.restoreGState()
            cg.setFillColor(accentSoft)
            cg.fillEllipse(in: CGRect(x: 42, y: 40, width: 26, height: 26))
            cg.setStrokeColor(accent)
            cg.setLineWidth(4.2)
            cg.strokeEllipse(in: CGRect(x: 42, y: 40, width: 26, height: 26))
            cg.setLineWidth(5.2)
            cg.move(to: CGPoint(x: 65, y: 63))
            cg.addLine(to: CGPoint(x: 76, y: 74))
            cg.strokePath()
        case .opsAlert:
            cg.setStrokeColor(accent)
            cg.setLineWidth(3.6)
            cg.strokeEllipse(in: CGRect(x: 20, y: 20, width: 56, height: 56))
            cg.setStrokeColor(accentMid)
            cg.setLineWidth(2.4)
            cg.strokeEllipse(in: CGRect(x: 29, y: 29, width: 38, height: 38))
            cg.setStrokeColor(cgColor(fromHex: strokeHex, alpha: 0.38))
            cg.strokeEllipse(in: CGRect(x: 38, y: 38, width: 20, height: 20))
            cg.setFillColor(cgColor(fromHex: strokeHex, alpha: 0.22))
            cg.move(to: CGPoint(x: 48, y: 48))
            cg.addArc(center: CGPoint(x: 48, y: 48), radius: 27, startAngle: -1.15, endAngle: -0.42, clockwise: false)
            cg.closePath()
            cg.fillPath()
            cg.setStrokeColor(accent)
            cg.setLineWidth(3.2)
            cg.move(to: CGPoint(x: 48, y: 48))
            cg.addLine(to: CGPoint(x: 48 + cos(-0.42) * 27, y: 48 + sin(-0.42) * 27))
            cg.strokePath()
            cg.setFillColor(accent)
            cg.fillEllipse(in: CGRect(x: 44, y: 44, width: 8, height: 8))
            let bx = 48 + cos(-0.78) * 18.5
            let by = 48 + sin(-0.78) * 18.5
            cg.fillEllipse(in: CGRect(x: bx - 4.4, y: by - 4.4, width: 8.8, height: 8.8))
        case .designPalette:
            let centers = [
                CGPoint(x: 48, y: 37),
                CGPoint(x: 37, y: 56),
                CGPoint(x: 59, y: 56)
            ]
            cg.setFillColor(cgColor(fromHex: strokeHex, alpha: 0.20))
            cg.setStrokeColor(accent)
            cg.setLineWidth(3.6)
            for c in centers {
                let rect = CGRect(x: c.x - 16.5, y: c.y - 16.5, width: 33, height: 33)
                cg.fillEllipse(in: rect)
                cg.strokeEllipse(in: rect)
            }
            cg.setFillColor(accent)
            cg.fillEllipse(in: CGRect(x: 44, y: 45.5, width: 8, height: 8))
        case .designVector:
            cg.setStrokeColor(accentMid)
            cg.setLineWidth(2.6)
            cg.move(to: CGPoint(x: 24, y: 29))
            cg.addLine(to: CGPoint(x: 72, y: 29))
            cg.strokePath()
            cg.setStrokeColor(accent)
            cg.setLineWidth(3.4)
            cg.move(to: CGPoint(x: 22, y: 56))
            cg.addCurve(to: CGPoint(x: 74, y: 56), control1: CGPoint(x: 22, y: 29), control2: CGPoint(x: 74, y: 29))
            cg.strokePath()
            cg.setFillColor(accent)
            cg.fillEllipse(in: CGRect(x: 19.5, y: 24.5, width: 9, height: 9))
            cg.fillEllipse(in: CGRect(x: 67.5, y: 24.5, width: 9, height: 9))
            cg.fill(CGRect(x: 44.5, y: 25.5, width: 7, height: 7))
            cg.saveGState()
            cg.setBlendMode(.clear)
            cg.addLines(between: [
                CGPoint(x: 48, y: 38),
                CGPoint(x: 34, y: 61),
                CGPoint(x: 39, y: 76),
                CGPoint(x: 57, y: 76),
                CGPoint(x: 62, y: 61)
            ])
            cg.closePath()
            cg.fillPath()
            cg.restoreGState()
            cg.setFillColor(accent)
            cg.addLines(between: [
                CGPoint(x: 48, y: 42),
                CGPoint(x: 37, y: 61),
                CGPoint(x: 41, y: 74),
                CGPoint(x: 55, y: 74),
                CGPoint(x: 59, y: 61)
            ])
            cg.closePath()
            cg.fillPath()
            cg.saveGState()
            cg.setBlendMode(.clear)
            cg.setLineWidth(2.4)
            cg.move(to: CGPoint(x: 48, y: 42))
            cg.addLine(to: CGPoint(x: 48, y: 58))
            cg.strokePath()
            cg.fillEllipse(in: CGRect(x: 45, y: 56.5, width: 6, height: 6))
            cg.restoreGState()
        case .design3D:
            let top = CGPoint(x: 48, y: 18)
            let bottom = CGPoint(x: 48, y: 78)
            let left = CGPoint(x: 21, y: 48)
            let right = CGPoint(x: 75, y: 48)
            let front = CGPoint(x: 48, y: 58)
            let back = CGPoint(x: 48, y: 38)
            cg.setFillColor(accentSoft)
            cg.addLines(between: [top, right, front, left])
            cg.closePath()
            cg.fillPath()
            cg.setStrokeColor(cgColor(fromHex: strokeHex, alpha: 0.36))
            cg.setLineWidth(2.6)
            cg.move(to: left)
            cg.addLine(to: back)
            cg.addLine(to: right)
            cg.move(to: top)
            cg.addLine(to: back)
            cg.addLine(to: bottom)
            cg.strokePath()
            cg.setStrokeColor(accent)
            cg.setLineWidth(3.8)
            cg.addLines(between: [top, right, bottom, left])
            cg.closePath()
            cg.strokePath()
            cg.move(to: left)
            cg.addLine(to: front)
            cg.addLine(to: right)
            cg.move(to: top)
            cg.addLine(to: front)
            cg.addLine(to: bottom)
            cg.strokePath()
        case .designPhoto:
            let body = CGPath(roundedRect: CGRect(x: 18, y: 32, width: 60, height: 40), cornerWidth: 10, cornerHeight: 10, transform: nil)
            cg.setFillColor(accentSoft)
            cg.addPath(body)
            cg.fillPath()
            cg.setStrokeColor(accent)
            cg.setLineWidth(3.8)
            cg.addPath(body)
            cg.strokePath()
            cg.move(to: CGPoint(x: 34, y: 32))
            cg.addLine(to: CGPoint(x: 39, y: 23))
            cg.addLine(to: CGPoint(x: 57, y: 23))
            cg.addLine(to: CGPoint(x: 62, y: 32))
            cg.strokePath()
            cg.setLineWidth(3.8)
            cg.strokeEllipse(in: CGRect(x: 36, y: 40, width: 24, height: 24))
            cg.setStrokeColor(accentMid)
            cg.setLineWidth(2.2)
            cg.strokeEllipse(in: CGRect(x: 42, y: 46, width: 12, height: 12))
            cg.setFillColor(accent)
            cg.fillEllipse(in: CGRect(x: 65, y: 38.5, width: 6.4, height: 6.4))
        case .mediaMusic:
            cg.setStrokeColor(accent)
            cg.setLineWidth(4.4)
            cg.move(to: CGPoint(x: 39, y: 63))
            cg.addLine(to: CGPoint(x: 39, y: 28))
            cg.move(to: CGPoint(x: 69, y: 56))
            cg.addLine(to: CGPoint(x: 69, y: 21))
            cg.strokePath()
            cg.setFillColor(accent)
            cg.addLines(between: [
                CGPoint(x: 37, y: 26),
                CGPoint(x: 71, y: 18),
                CGPoint(x: 71, y: 27),
                CGPoint(x: 37, y: 35)
            ])
            cg.closePath()
            cg.fillPath()
            cg.saveGState()
            cg.translateBy(x: 32, y: 64)
            cg.rotate(by: -0.3)
            cg.fillEllipse(in: CGRect(x: -9.5, y: -7, width: 19, height: 14))
            cg.restoreGState()
            cg.saveGState()
            cg.translateBy(x: 62, y: 57)
            cg.rotate(by: -0.3)
            cg.fillEllipse(in: CGRect(x: -9.5, y: -7, width: 19, height: 14))
            cg.restoreGState()
        case .mediaVideo:
            let screen = CGPath(roundedRect: CGRect(x: 18, y: 26, width: 60, height: 44), cornerWidth: 12, cornerHeight: 12, transform: nil)
            cg.setFillColor(accentSoft)
            cg.addPath(screen)
            cg.fillPath()
            cg.setStrokeColor(accent)
            cg.setLineWidth(4.0)
            cg.addPath(screen)
            cg.strokePath()
            cg.setFillColor(accent)
            cg.setLineWidth(2.6)
            cg.addLines(between: [
                CGPoint(x: 42, y: 38),
                CGPoint(x: 60, y: 48),
                CGPoint(x: 42, y: 58)
            ])
            cg.closePath()
            cg.drawPath(using: .fillStroke)
        case .mediaPodcast:
            cg.setFillColor(accent)
            cg.addPath(CGPath(roundedRect: CGRect(x: 40, y: 23, width: 16, height: 29), cornerWidth: 8, cornerHeight: 8, transform: nil))
            cg.fillPath()
            cg.saveGState()
            cg.setBlendMode(.clear)
            cg.setLineWidth(2.0)
            cg.move(to: CGPoint(x: 43, y: 33))
            cg.addLine(to: CGPoint(x: 53, y: 33))
            cg.move(to: CGPoint(x: 43, y: 40))
            cg.addLine(to: CGPoint(x: 53, y: 40))
            cg.strokePath()
            cg.restoreGState()
            cg.setStrokeColor(accent)
            cg.setLineWidth(3.8)
            cg.addArc(center: CGPoint(x: 48, y: 44), radius: 14.5, startAngle: 0, endAngle: .pi, clockwise: false)
            cg.strokePath()
            cg.move(to: CGPoint(x: 48, y: 59))
            cg.addLine(to: CGPoint(x: 48, y: 72))
            cg.move(to: CGPoint(x: 37, y: 72))
            cg.addLine(to: CGPoint(x: 59, y: 72))
            cg.strokePath()
            cg.setStrokeColor(accentMid)
            cg.setLineWidth(3.0)
            cg.addArc(center: CGPoint(x: 48, y: 41), radius: 26, startAngle: -.pi * 0.24, endAngle: .pi * 0.24, clockwise: false)
            cg.strokePath()
            cg.addArc(center: CGPoint(x: 48, y: 41), radius: 26, startAngle: .pi * 0.76, endAngle: .pi * 1.24, clockwise: false)
            cg.strokePath()
        case .mediaGame:
            cg.move(to: CGPoint(x: 31, y: 33))
            cg.addLine(to: CGPoint(x: 65, y: 33))
            cg.addCurve(to: CGPoint(x: 78, y: 60), control1: CGPoint(x: 75, y: 33), control2: CGPoint(x: 80, y: 49))
            cg.addCurve(to: CGPoint(x: 63, y: 62), control1: CGPoint(x: 76, y: 69), control2: CGPoint(x: 67, y: 68))
            cg.addLine(to: CGPoint(x: 58, y: 56))
            cg.addLine(to: CGPoint(x: 38, y: 56))
            cg.addLine(to: CGPoint(x: 33, y: 62))
            cg.addCurve(to: CGPoint(x: 18, y: 60), control1: CGPoint(x: 29, y: 68), control2: CGPoint(x: 20, y: 69))
            cg.addCurve(to: CGPoint(x: 31, y: 33), control1: CGPoint(x: 16, y: 49), control2: CGPoint(x: 21, y: 33))
            cg.closePath()
            cg.setFillColor(accentSoft)
            cg.setStrokeColor(accent)
            cg.setLineWidth(3.8)
            cg.drawPath(using: .fillStroke)
            cg.setLineWidth(3.6)
            cg.move(to: CGPoint(x: 32, y: 39.5))
            cg.addLine(to: CGPoint(x: 32, y: 50.5))
            cg.move(to: CGPoint(x: 26.5, y: 45))
            cg.addLine(to: CGPoint(x: 37.5, y: 45))
            cg.strokePath()
            cg.setFillColor(accent)
            cg.fillEllipse(in: CGRect(x: 56.5, y: 40, width: 6.4, height: 6.4))
            cg.fillEllipse(in: CGRect(x: 63.5, y: 45.5, width: 6.4, height: 6.4))
        case .toolBrowser:
            cg.setFillColor(accentSoft)
            cg.fillEllipse(in: CGRect(x: 20, y: 20, width: 56, height: 56))
            cg.setStrokeColor(accent)
            cg.setLineWidth(4.0)
            cg.strokeEllipse(in: CGRect(x: 20, y: 20, width: 56, height: 56))
            cg.setLineWidth(2.6)
            cg.move(to: CGPoint(x: 48, y: 21))
            cg.addLine(to: CGPoint(x: 48, y: 26))
            cg.move(to: CGPoint(x: 48, y: 70))
            cg.addLine(to: CGPoint(x: 48, y: 75))
            cg.move(to: CGPoint(x: 21, y: 48))
            cg.addLine(to: CGPoint(x: 26, y: 48))
            cg.move(to: CGPoint(x: 70, y: 48))
            cg.addLine(to: CGPoint(x: 75, y: 48))
            cg.strokePath()
            cg.saveGState()
            cg.translateBy(x: 48, y: 48)
            cg.rotate(by: .pi / 4.0)
            cg.setFillColor(accent)
            cg.addLines(between: [
                CGPoint(x: 0, y: -19),
                CGPoint(x: 6.5, y: 0),
                CGPoint(x: -6.5, y: 0)
            ])
            cg.closePath()
            cg.fillPath()
            cg.setFillColor(accentMid)
            cg.addLines(between: [
                CGPoint(x: 0, y: 19),
                CGPoint(x: 6.5, y: 0),
                CGPoint(x: -6.5, y: 0)
            ])
            cg.closePath()
            cg.fillPath()
            cg.restoreGState()
        case .toolClipboard:
            let board = CGPath(roundedRect: CGRect(x: 24, y: 26, width: 48, height: 50), cornerWidth: 9, cornerHeight: 9, transform: nil)
            cg.setFillColor(accentSoft)
            cg.addPath(board)
            cg.fillPath()
            cg.setStrokeColor(accent)
            cg.setLineWidth(3.8)
            cg.addPath(board)
            cg.strokePath()
            cg.saveGState()
            cg.setBlendMode(.clear)
            cg.addPath(CGPath(roundedRect: CGRect(x: 34, y: 18, width: 28, height: 15), cornerWidth: 6, cornerHeight: 6, transform: nil))
            cg.fillPath()
            cg.restoreGState()
            cg.setFillColor(accent)
            cg.addPath(CGPath(roundedRect: CGRect(x: 37, y: 20, width: 22, height: 11), cornerWidth: 4.5, cornerHeight: 4.5, transform: nil))
            cg.fillPath()
            cg.setStrokeColor(accent)
            cg.setLineWidth(3.4)
            cg.move(to: CGPoint(x: 32, y: 46))
            cg.addLine(to: CGPoint(x: 35, y: 49))
            cg.addLine(to: CGPoint(x: 40, y: 43))
            cg.move(to: CGPoint(x: 46, y: 46))
            cg.addLine(to: CGPoint(x: 63, y: 46))
            cg.move(to: CGPoint(x: 32, y: 60))
            cg.addLine(to: CGPoint(x: 35, y: 63))
            cg.addLine(to: CGPoint(x: 40, y: 57))
            cg.move(to: CGPoint(x: 46, y: 60))
            cg.addLine(to: CGPoint(x: 59, y: 60))
            cg.strokePath()
        case .toolArchive:
            let box = CGPath(roundedRect: CGRect(x: 21, y: 22, width: 54, height: 52), cornerWidth: 10, cornerHeight: 10, transform: nil)
            cg.setFillColor(accentSoft)
            cg.addPath(box)
            cg.fillPath()
            cg.setStrokeColor(accent)
            cg.setLineWidth(4.0)
            cg.addPath(box)
            cg.strokePath()
            cg.setFillColor(accent)
            for idx in 0..<5 {
                let isLeft = idx % 2 == 0
                let x: CGFloat = isLeft ? 42.5 : 48.0
                let y: CGFloat = 25.5 + CGFloat(idx) * 5.4
                cg.fill(CGRect(x: x, y: y, width: 6.0, height: 3.4))
            }
            let tab = CGPath(roundedRect: CGRect(x: 42, y: 53.5, width: 12, height: 15), cornerWidth: 4.5, cornerHeight: 4.5, transform: nil)
            cg.addPath(tab)
            cg.fillPath()
            cg.saveGState()
            cg.setBlendMode(.clear)
            cg.fillEllipse(in: CGRect(x: 45.2, y: 59, width: 5.6, height: 5.6))
            cg.restoreGState()
        case .toolClean:
            cg.setStrokeColor(accent)
            cg.setLineWidth(4.6)
            cg.addArc(center: CGPoint(x: 48, y: 56), radius: 24, startAngle: .pi * 0.85, endAngle: .pi * 2.15, clockwise: false)
            cg.strokePath()
            cg.setLineWidth(4.2)
            cg.move(to: CGPoint(x: 48, y: 56))
            cg.addLine(to: CGPoint(x: 61, y: 39))
            cg.strokePath()
            cg.setFillColor(accent)
            cg.fillEllipse(in: CGRect(x: 43, y: 51, width: 10, height: 10))
            drawFourPointStar(in: cg, center: CGPoint(x: 70, y: 27), outer: 9.0, inner: 2.7, fill: true)
        case .socialIm:
            let back = CGPath(roundedRect: CGRect(x: 34, y: 23, width: 42, height: 29), cornerWidth: 11, cornerHeight: 11, transform: nil)
            cg.setStrokeColor(accentMid)
            cg.setLineWidth(3.4)
            cg.addPath(back)
            cg.strokePath()
            cg.move(to: CGPoint(x: 64, y: 52))
            cg.addLine(to: CGPoint(x: 71, y: 59))
            cg.addLine(to: CGPoint(x: 57, y: 52))
            cg.strokePath()
            let front = CGPath(roundedRect: CGRect(x: 20, y: 38, width: 44, height: 30), cornerWidth: 11, cornerHeight: 11, transform: nil)
            cg.saveGState()
            cg.setBlendMode(.clear)
            cg.addPath(CGPath(roundedRect: CGRect(x: 17, y: 35, width: 50, height: 36), cornerWidth: 13, cornerHeight: 13, transform: nil))
            cg.fillPath()
            cg.restoreGState()
            cg.setFillColor(accentSoft)
            cg.addPath(front)
            cg.fillPath()
            cg.setStrokeColor(accent)
            cg.setLineWidth(3.8)
            cg.addPath(front)
            cg.strokePath()
            cg.move(to: CGPoint(x: 32, y: 68))
            cg.addLine(to: CGPoint(x: 25, y: 76))
            cg.addLine(to: CGPoint(x: 40, y: 68))
            cg.strokePath()
            cg.setFillColor(accent)
            cg.fillEllipse(in: CGRect(x: 30.5, y: 50.5, width: 5, height: 5))
            cg.fillEllipse(in: CGRect(x: 39.5, y: 50.5, width: 5, height: 5))
            cg.fillEllipse(in: CGRect(x: 48.5, y: 50.5, width: 5, height: 5))
        case .socialMeeting:
            let body = CGPath(roundedRect: CGRect(x: 18, y: 31, width: 40, height: 34), cornerWidth: 9, cornerHeight: 9, transform: nil)
            cg.setFillColor(accentSoft)
            cg.addPath(body)
            cg.fillPath()
            cg.setStrokeColor(accent)
            cg.setLineWidth(4.0)
            cg.addPath(body)
            cg.strokePath()
            cg.addLines(between: [
                CGPoint(x: 58, y: 42),
                CGPoint(x: 78, y: 32),
                CGPoint(x: 78, y: 64),
                CGPoint(x: 58, y: 54)
            ])
            cg.closePath()
            cg.setFillColor(accentSoft)
            cg.drawPath(using: .fillStroke)
            cg.setFillColor(accent)
            cg.fillEllipse(in: CGRect(x: 27, y: 40, width: 7, height: 7))
        case .socialRss:
            cg.setFillColor(accent)
            cg.fillEllipse(in: CGRect(x: 22, y: 60, width: 14, height: 14))
            cg.setStrokeColor(accent)
            cg.setLineWidth(5.2)
            cg.addArc(center: CGPoint(x: 29, y: 67), radius: 24, startAngle: -.pi / 2.0, endAngle: 0, clockwise: false)
            cg.strokePath()
            cg.addArc(center: CGPoint(x: 29, y: 67), radius: 41, startAngle: -.pi / 2.0, endAngle: 0, clockwise: false)
            cg.strokePath()
        case .socialGlobe:
            cg.saveGState()
            cg.translateBy(x: 48, y: 48)
            cg.rotate(by: -.pi / 6.0)
            cg.setStrokeColor(accentMid)
            cg.setLineWidth(3.4)
            let ringBack = CGMutablePath()
            for step in 0...32 {
                let angle = .pi + CGFloat(step) * (.pi / 32.0)
                let pt = CGPoint(x: cos(angle) * 33.0, y: sin(angle) * 10.5)
                if step == 0 {
                    ringBack.move(to: pt)
                } else {
                    ringBack.addLine(to: pt)
                }
            }
            cg.addPath(ringBack)
            cg.strokePath()
            cg.restoreGState()

            cg.setFillColor(accentSoft)
            cg.fillEllipse(in: CGRect(x: 28, y: 28, width: 40, height: 40))
            cg.setStrokeColor(accent)
            cg.setLineWidth(3.8)
            cg.strokeEllipse(in: CGRect(x: 28, y: 28, width: 40, height: 40))

            cg.saveGState()
            cg.translateBy(x: 48, y: 48)
            cg.rotate(by: -.pi / 6.0)
            let ringFront = CGMutablePath()
            for step in 0...32 {
                let angle = CGFloat(step) * (.pi / 32.0)
                let pt = CGPoint(x: cos(angle) * 33.0, y: sin(angle) * 10.5)
                if step == 0 {
                    ringFront.move(to: pt)
                } else {
                    ringFront.addLine(to: pt)
                }
            }
            cg.setBlendMode(.clear)
            cg.setLineWidth(7.0)
            cg.addPath(ringFront)
            cg.strokePath()
            cg.setBlendMode(.normal)
            cg.setStrokeColor(accent)
            cg.setLineWidth(4.0)
            cg.addPath(ringFront)
            cg.strokePath()
            cg.restoreGState()
        case .brandAppIcon:
            cg.addPath(CGPath(roundedRect: CGRect(x: 18, y: 18, width: 28, height: 28), cornerWidth: 7, cornerHeight: 7, transform: nil))
            cg.strokePath()
            cg.addPath(CGPath(roundedRect: CGRect(x: 50, y: 50, width: 28, height: 28), cornerWidth: 7, cornerHeight: 7, transform: nil))
            cg.strokePath()
            cg.move(to: CGPoint(x: 53, y: 28))
            cg.addLine(to: CGPoint(x: 69, y: 28))
            cg.addQuadCurve(to: CGPoint(x: 76, y: 35), control: CGPoint(x: 76, y: 28))
            cg.addLine(to: CGPoint(x: 76, y: 42))
            cg.strokePath()
            cg.move(to: CGPoint(x: 43, y: 68))
            cg.addLine(to: CGPoint(x: 27, y: 68))
            cg.addQuadCurve(to: CGPoint(x: 20, y: 61), control: CGPoint(x: 20, y: 68))
            cg.addLine(to: CGPoint(x: 20, y: 54))
            cg.strokePath()
        }
    }

    private static func drawFourPointStar(in cg: CGContext, center: CGPoint, outer: CGFloat, inner: CGFloat, fill: Bool) {
        var pts: [CGPoint] = []
        for idx in 0..<8 {
            let angle = CGFloat(idx) * (.pi / 4.0) - (.pi / 2.0)
            let radius = (idx % 2 == 0) ? outer : inner
            pts.append(CGPoint(x: center.x + cos(angle) * radius, y: center.y + sin(angle) * radius))
        }
        cg.addLines(between: pts)
        cg.closePath()
        if fill {
            cg.fillPath()
        } else {
            cg.strokePath()
        }
    }

    private static func rgbComponents(fromHex hex: String) -> (CGFloat, CGFloat, CGFloat) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)
        let r = CGFloat((value >> 16) & 0xFF) / 255.0
        let g = CGFloat((value >> 8) & 0xFF) / 255.0
        let b = CGFloat(value & 0xFF) / 255.0
        return (r, g, b)
    }

    private static func luminance(ofHex hex: String) -> CGFloat {
        let (r, g, b) = rgbComponents(fromHex: hex)
        return 0.2126 * r + 0.7152 * g + 0.0722 * b
    }

    private static func cgColor(fromHex hex: String, alpha: CGFloat = 1.0) -> CGColor {
        let (r, g, b) = rgbComponents(fromHex: hex)
        return CGColor(red: r, green: g, blue: b, alpha: alpha)
    }
}
