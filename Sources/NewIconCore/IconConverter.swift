import AppKit
import CryptoKit
import Foundation

public enum IconConverter {
    public static let allowedExtensions: Set<String> = ["icns", "png", "jpg", "jpeg", "webp"]

    public static func isSupportedExtension(_ url: URL) -> Bool {
        allowedExtensions.contains(url.pathExtension.lowercased())
    }

    public static func sha256Hex(of data: Data) -> String {
        let digest = SHA256.hash(data: data)
        return digest.map { String(format: "%02x", $0) }.joined()
    }

    public static func sha256Hex(ofFile url: URL) throws -> String {
        let data = try Data(contentsOf: url)
        return sha256Hex(of: data)
    }

    public static func validateIconFile(_ url: URL) throws -> (data: Data, sha256: String, image: NSImage) {
        guard isSupportedExtension(url) else {
            throw EngineError.iconFileInvalid("不支持的格式：\(url.pathExtension)，仅支持 .icns/.png/.jpg/.webp")
        }
        guard FileManager.default.fileExists(atPath: url.path) else {
            throw EngineError.iconFileInvalid("文件不存在：\(url.path)")
        }
        guard let data = try? Data(contentsOf: url), !data.isEmpty else {
            throw EngineError.iconFileInvalid("无法读取文件内容：\(url.path)")
        }
        guard let image = NSImage(data: data), image.isValid, !image.representations.isEmpty else {
            throw EngineError.iconFileInvalid("图像无法解码：\(url.lastPathComponent)")
        }
        return (data, sha256Hex(of: data), image)
    }

    public static func loadImage(from url: URL) throws -> NSImage {
        let result = try validateIconFile(url)
        return result.image
    }

    public static func cacheSizeBytes(in cacheDir: URL) -> Int64 {
        let fm = FileManager.default
        guard let enumerator = fm.enumerator(at: cacheDir, includingPropertiesForKeys: [.fileSizeKey]) else {
            return 0
        }
        var total: Int64 = 0
        for case let fileURL as URL in enumerator {
            if let values = try? fileURL.resourceValues(forKeys: [.fileSizeKey]),
               let size = values.fileSize {
                total += Int64(size)
            }
        }
        return total
    }

    public static func clearCache(in cacheDir: URL) throws {
        let fm = FileManager.default
        if fm.fileExists(atPath: cacheDir.path) {
            try fm.removeItem(at: cacheDir)
        }
        try fm.createDirectory(at: cacheDir, withIntermediateDirectories: true)
    }
}
