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
        case officeDoc
        case officeChat
        case officeMail
        case officeSheet
        case devTerminal
        case devCode
        case devGit
        case devDb
        case opsServer
        case opsNetwork
        case opsShield
        case opsMonitor
        case brandAppIcon
    }
}

public enum BuiltinIcons {
    public static let defaultFallbackFilename = "unified-fallback.png"
    public static let defaultFallbackRef = "library://unified-fallback.png"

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
        let colors = [cgColor(fromHex: def.startHex), cgColor(fromHex: def.endHex)] as CFArray
        let locations: [CGFloat] = [0.0, 1.0]
        if let gradient = CGGradient(colorsSpace: colorSpace, colors: colors, locations: locations) {
            cg.drawLinearGradient(
                gradient,
                start: CGPoint(x: 0, y: 0),
                end: CGPoint(x: 96, y: 96),
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
        }

        let sheenColors = [
            CGColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.16),
            CGColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.0)
        ] as CFArray
        if let sheen = CGGradient(colorsSpace: colorSpace, colors: sheenColors, locations: [0.0, 1.0]) {
            cg.drawLinearGradient(
                sheen,
                start: CGPoint(x: 0, y: 0),
                end: CGPoint(x: 0, y: 46),
                options: []
            )
        }

        cg.setStrokeColor(cgColor(fromHex: def.strokeHex))
        cg.setFillColor(cgColor(fromHex: def.strokeHex))
        cg.setLineWidth(def.glyph == .brandAppIcon ? 6.0 : 4.5)
        cg.setLineCap(.round)
        cg.setLineJoin(.round)

        drawGlyph(def.glyph, in: cg, strokeHex: def.strokeHex)
        cg.restoreGState()

        return rep.representation(using: .png, properties: [:]) ?? Data()
    }

    private static func drawGlyph(_ glyph: BuiltinIconDefinition.BuiltinGlyph, in cg: CGContext, strokeHex: String) {
        let accent = cgColor(fromHex: strokeHex)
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

    private static func cgColor(fromHex hex: String) -> CGColor {
        let cleaned = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)
        let r = CGFloat((value >> 16) & 0xFF) / 255.0
        let g = CGFloat((value >> 8) & 0xFF) / 255.0
        let b = CGFloat(value & 0xFF) / 255.0
        return CGColor(red: r, green: g, blue: b, alpha: 1.0)
    }
}
