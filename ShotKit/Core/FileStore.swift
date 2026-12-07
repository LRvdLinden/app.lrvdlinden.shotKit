import AppKit
import UniformTypeIdentifiers

/// Saving, copying and the short capture history.
enum FileStore {
    // MARK: Folders

    static var defaultFolder: URL {
        FileManager.default.urls(for: .picturesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("ShotKit", isDirectory: true)
    }

    static var moviesFolder: URL {
        FileManager.default.urls(for: .moviesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("ShotKit", isDirectory: true)
    }

    private static var customFolder: URL? {
        guard let data = UserDefaults.standard.data(forKey: PrefKey.folderBookmark) else { return nil }
        var stale = false
        let url = try? URL(resolvingBookmarkData: data, options: [.withSecurityScope], relativeTo: nil, bookmarkDataIsStale: &stale)
        if let url, stale { setCustomFolder(url) }
        return url
    }

    /// Runs `body` with the output folder, holding its security scope when it is a folder the user chose.
    static func withOutputFolder<T>(_ body: (URL) throws -> T) throws -> T {
        if let url = customFolder {
            let ok = url.startAccessingSecurityScopedResource()
            defer { if ok { url.stopAccessingSecurityScopedResource() } }
            return try body(url)
        }
        let url = defaultFolder
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return try body(url)
    }

    static var folderDisplayPath: String {
        guard let url = customFolder else { return "~/Pictures/ShotKit" }
        return (url.path as NSString).abbreviatingWithTildeInPath
    }

    static func setCustomFolder(_ url: URL) {
        if let data = try? url.bookmarkData(options: [.withSecurityScope], includingResourceValuesForKeys: nil, relativeTo: nil) {
            UserDefaults.standard.set(data, forKey: PrefKey.folderBookmark)
        }
    }

    static func resetFolder() {
        UserDefaults.standard.removeObject(forKey: PrefKey.folderBookmark)
    }

    // MARK: Encoding

    static func fileName(ext: String, prefix: String = "ShotKit") -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd HH.mm.ss"
        return "\(prefix) \(f.string(from: .now)).\(ext)"
    }

    static func data(for image: CGImage, format: FileFormat = Prefs.fileFormat) -> Data? {
        let rep = NSBitmapImageRep(cgImage: image)
        switch format {
        case .png: return rep.representation(using: .png, properties: [:])
        case .jpg: return rep.representation(using: .jpeg, properties: [.compressionFactor: 0.9])
        }
    }

    // MARK: Actions

    @discardableResult
    static func save(_ image: CGImage) throws -> URL {
        let format = Prefs.fileFormat
        guard let data = data(for: image, format: format) else { throw CocoaError(.fileWriteUnknown) }
        return try withOutputFolder { folder in
            let url = folder.appendingPathComponent(fileName(ext: format.ext))
            try data.write(to: url, options: .atomic)
            return url
        }
    }

    static func copy(_ image: CGImage) {
        let pb = NSPasteboard.general
        pb.clearContents()
        let rep = NSBitmapImageRep(cgImage: image)
        if let png = rep.representation(using: .png, properties: [:]) { pb.setData(png, forType: .png) }
        if let tiff = rep.tiffRepresentation { pb.setData(tiff, forType: .tiff) }
    }

    static func copy(text: String) {
        let pb = NSPasteboard.general
        pb.clearContents()
        pb.setString(text, forType: .string)
    }

    static func temporaryFile(for image: CGImage) -> URL? {
        guard let data = data(for: image, format: .png) else { return nil }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(fileName(ext: "png"))
        return (try? data.write(to: url, options: .atomic)) != nil ? url : nil
    }

    static func imageFromPasteboard() -> CGImage? {
        guard let image = NSImage(pasteboard: .general) else { return nil }
        return image.cgImage(forProposedRect: nil, context: nil, hints: nil)
    }

    static func image(at url: URL) -> CGImage? {
        guard let src = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
        return CGImageSourceCreateImageAtIndex(src, 0, nil)
    }

    // MARK: History (last 10 captures, kept inside the app container)

    static let historyLimit = 10

    static var historyFolder: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let url = base.appendingPathComponent("History", isDirectory: true)
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    static func addToHistory(_ image: CGImage) {
        guard let data = data(for: image, format: .png) else { return }
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyyMMdd-HHmmss-SSS"
        try? data.write(to: historyFolder.appendingPathComponent("\(f.string(from: .now)).png"), options: .atomic)
        let all = history()
        for url in all.dropFirst(historyLimit) { try? FileManager.default.removeItem(at: url) }
    }

    /// Newest first.
    static func history() -> [URL] {
        let urls = (try? FileManager.default.contentsOfDirectory(at: historyFolder, includingPropertiesForKeys: nil)) ?? []
        return urls.filter { $0.pathExtension == "png" }.sorted { $0.lastPathComponent > $1.lastPathComponent }
    }

    static func historyTitle(for url: URL) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyyMMdd-HHmmss-SSS"
        guard let date = f.date(from: url.deletingPathExtension().lastPathComponent) else { return url.lastPathComponent }
        return date.formatted(date: .abbreviated, time: .standard)
    }

    static func clearHistory() {
        for url in history() { try? FileManager.default.removeItem(at: url) }
    }
}
