import AppKit
import Foundation
import PDFCore
import SwiftUI
import UniformTypeIdentifiers

@MainActor
final class AppModel: ObservableObject {
    static let shared = AppModel()

    enum Status: Equatable {
        case pending
        case working(Double, String)
        case done(CompressionReport, URL)
        case failed(String)
        case needsPassword

        static func == (l: Status, r: Status) -> Bool {
            switch (l, r) {
            case (.pending, .pending), (.needsPassword, .needsPassword): return true
            case let (.working(a, b), .working(c, d)): return a == c && b == d
            case let (.done(_, a), .done(_, b)): return a == b
            case let (.failed(a), .failed(b)): return a == b
            default: return false
            }
        }
    }

    struct FileItem: Identifiable {
        let id = UUID()
        let url: URL
        let originalSize: Int
        var addedIndex = 0
        var status: Status = .pending
        var password: String = ""
        /// Master mode selections (0-based page indices / image object numbers).
        var protectedPages: Set<Int> = []
        var protectedImages: Set<Int> = []
        var pageColorModes: [Int: ColorMode] = [:]
        var protectedCount: Int { protectedPages.count + protectedImages.count + pageColorModes.count }
    }

    enum SortKey: String, CaseIterable, Identifiable {
        case added, name, size, saved, manual
        var id: String { rawValue }
        var title: String {
            switch self {
            case .added: return L("Order added")
            case .name: return L("Name")
            case .size: return L("Size")
            case .saved: return L("Savings")
            case .manual: return L("Manual")
            }
        }
    }

    enum OutputMode: String, CaseIterable, Identifiable {
        case nextToOriginal, folder
        var id: String { rawValue }
        var title: String {
            switch self {
            case .nextToOriginal: return L("Next to the original")
            case .folder: return L("In the chosen folder")
            }
        }
    }

    @Published var files: [FileItem] = []
    @Published var isProcessing = false
    @Published var passwordRequest: FileItem.ID? = nil
    @Published var masterFile: FileItem.ID? = nil
    @Published var masterMode: Bool { didSet { save() } }
    @Published var colorMode: ColorMode { didSet { save() } }
    @Published var sortKey: SortKey { didSet { save(); applySort() } }
    @Published var sortAscending: Bool { didSet { save(); applySort() } }
    private var addCounter = 0

    @Published var preset: CompressionPreset { didSet { save() } }
    @Published var manualDPI: Double { didSet { save() } }
    @Published var manualQuality: Double { didSet { save() } }
    @Published var removeEditorData: Bool { didSet { save() } }
    @Published var outputMode: OutputMode { didSet { save() } }
    @Published var outputFolder: URL? { didSet { save() } }
    @Published var suffix: String { didSet { save() } }

    private let defaults = UserDefaults.standard

    private init() {
        preset = CompressionPreset(rawValue: defaults.string(forKey: "preset") ?? "") ?? .optimal
        manualDPI = defaults.object(forKey: "manualDPI") as? Double ?? 150
        manualQuality = defaults.object(forKey: "manualQuality") as? Double ?? 70
        removeEditorData = defaults.object(forKey: "removeEditorData") as? Bool ?? true
        outputMode = OutputMode(rawValue: defaults.string(forKey: "outputMode") ?? "") ?? .nextToOriginal
        outputFolder = defaults.url(forKey: "outputFolder")
        suffix = defaults.string(forKey: "suffix") ?? "_compressed"
        masterMode = defaults.object(forKey: "masterMode") as? Bool ?? false
        colorMode = ColorMode(rawValue: defaults.string(forKey: "colorMode") ?? "") ?? .color
        sortKey = SortKey(rawValue: defaults.string(forKey: "sortKey") ?? "") ?? .added
        sortAscending = defaults.object(forKey: "sortAscending") as? Bool ?? true
    }

    private func save() {
        defaults.set(preset.rawValue, forKey: "preset")
        defaults.set(manualDPI, forKey: "manualDPI")
        defaults.set(manualQuality, forKey: "manualQuality")
        defaults.set(removeEditorData, forKey: "removeEditorData")
        defaults.set(outputMode.rawValue, forKey: "outputMode")
        defaults.set(outputFolder, forKey: "outputFolder")
        defaults.set(suffix, forKey: "suffix")
        defaults.set(masterMode, forKey: "masterMode")
        defaults.set(colorMode.rawValue, forKey: "colorMode")
        defaults.set(sortKey.rawValue, forKey: "sortKey")
        defaults.set(sortAscending, forKey: "sortAscending")
    }

    var settings: CompressionSettings {
        var s = CompressionSettings(preset: preset,
                                    manualDPI: Int(manualDPI.rounded()), manualQuality: Int(manualQuality.rounded()))
        s.removeEditorData = removeEditorData
        s.colorMode = colorMode
        return s
    }

    var jpegliBuiltIn: Bool { PDFCompressorInfo.jpegliAvailable }

    // MARK: Files

    func add(urls: [URL]) {
        var found: [URL] = []
        for url in urls {
            var isDir: ObjCBool = false
            guard FileManager.default.fileExists(atPath: url.path, isDirectory: &isDir) else { continue }
            if isDir.boolValue {
                let e = FileManager.default.enumerator(at: url, includingPropertiesForKeys: nil,
                                                       options: [.skipsHiddenFiles])
                while let f = e?.nextObject() as? URL {
                    if f.pathExtension.lowercased() == "pdf" { found.append(f) }
                }
            } else if url.pathExtension.lowercased() == "pdf" {
                found.append(url)
            }
        }
        for url in found where !files.contains(where: { $0.url == url }) {
            let size = (try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
            var item = FileItem(url: url, originalSize: size)
            addCounter += 1
            item.addedIndex = addCounter
            files.append(item)
        }
        applySort()
    }

    func openPanel() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = true
        panel.canChooseDirectories = true
        panel.allowedContentTypes = [.pdf, .folder]
        panel.message = L("Choose PDF files or folders")
        if panel.runModal() == .OK { add(urls: panel.urls) }
    }

    func chooseOutputFolder() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.canCreateDirectories = true
        panel.prompt = L("Choose")
        if panel.runModal() == .OK, let url = panel.url {
            FolderAccess.shared.remember(url)
            outputFolder = url
            outputMode = .folder
        }
    }

    // MARK: Sorting

    func applySort() {
        guard sortKey != .manual else { return }
        let asc = sortAscending
        func ordered(_ a: FileItem, _ b: FileItem, _ less: Bool, _ equal: Bool) -> Bool {
            if equal { return a.addedIndex < b.addedIndex }
            return asc ? less : !less
        }
        func saved(_ f: FileItem) -> Double {
            if case .done(let r, _) = f.status { return r.savedFraction }
            return -1
        }
        switch sortKey {
        case .added:
            files.sort { asc ? $0.addedIndex < $1.addedIndex : $0.addedIndex > $1.addedIndex }
        case .name:
            files.sort { a, b in
                let r = a.url.lastPathComponent.localizedStandardCompare(b.url.lastPathComponent)
                return ordered(a, b, r == .orderedAscending, r == .orderedSame)
            }
        case .size:
            files.sort { a, b in ordered(a, b, a.originalSize < b.originalSize, a.originalSize == b.originalSize) }
        case .saved:
            files.sort { a, b in ordered(a, b, saved(a) < saved(b), saved(a) == saved(b)) }
        case .manual:
            break
        }
    }

    /// Drag & drop reordering in the list switches to manual order.
    func move(from source: IndexSet, to destination: Int) {
        files.move(fromOffsets: source, toOffset: destination)
        if sortKey != .manual { sortKey = .manual }
    }

    func remove(_ id: FileItem.ID) {
        guard !isProcessing else { return }
        files.removeAll { $0.id == id }
    }

    func clear() {
        guard !isProcessing else { return }
        files.removeAll()
    }

    func reveal(_ url: URL) {
        NSWorkspace.shared.activateFileViewerSelecting([url])
    }

    var totalOriginal: Int {
        files.reduce(0) { acc, f in if case .done = f.status { return acc + f.originalSize }; return acc }
    }

    var totalCompressed: Int {
        files.reduce(0) { acc, f in if case .done(let r, _) = f.status { return acc + r.compressedSize }; return acc }
    }

    // MARK: Compression

    /// Folder the result of `input` is written to (before sandbox permission checks).
    private func targetFolder(for input: URL) -> URL {
        (outputMode == .folder ? outputFolder : nil) ?? input.deletingLastPathComponent()
    }

    private func outputURL(for input: URL, in dir: URL) -> URL {
        let base = input.deletingPathExtension().lastPathComponent + suffix
        var candidate = dir.appendingPathComponent(base).appendingPathExtension("pdf")
        var n = 2
        while FileManager.default.fileExists(atPath: candidate.path) {
            candidate = dir.appendingPathComponent("\(base) \(n)").appendingPathExtension("pdf")
            n += 1
        }
        return candidate
    }

    func compressAll() {
        guard !isProcessing else { return }
        let ids = files.filter {
            switch $0.status {
            case .pending, .failed: return true
            default: return false
            }
        }.map(\.id)
        guard !ids.isEmpty else { return }
        run(ids)
    }

    func recompressAll() {
        guard !isProcessing else { return }
        for i in files.indices { files[i].status = .pending }
        compressAll()
    }

    func submitPassword(_ password: String, for id: FileItem.ID) {
        guard let idx = files.firstIndex(where: { $0.id == id }) else { return }
        files[idx].password = password
        files[idx].status = .pending
        passwordRequest = nil
        if !isProcessing { run([id]) }
    }

    private func run(_ ids: [FileItem.ID]) {
        isProcessing = true
        let settings = self.settings
        Task {
            // Sandbox (App Store build): make sure we may write to every target folder,
            // asking the user once per folder.
            var writable: [String: URL?] = [:]
            for id in ids {
                guard let idx = files.firstIndex(where: { $0.id == id }) else { continue }
                let item = files[idx]
                let wanted = targetFolder(for: item.url)
                if writable[wanted.path] == nil {
                    writable[wanted.path] = .some(FolderAccess.shared.writableFolder(for: wanted))
                }
                guard let dirOpt = writable[wanted.path], let dir = dirOpt else {
                    files[idx].status = .failed(L("No access to the folder “%@” — allow access or choose a folder to save to", wanted.lastPathComponent))
                    continue
                }
                let out = outputURL(for: item.url, in: dir)
                var settings = settings
                if masterMode {
                    settings.protectedPages = item.protectedPages
                    settings.protectedImages = item.protectedImages
                    settings.pageColorModes = item.pageColorModes
                }
                files[idx].status = .working(0, L("Preparing…"))
                let result: Result<CompressionReport, Error> = await Task.detached(priority: .userInitiated) { () -> Result<CompressionReport, Error> in
                    do {
                        let r = try PDFCompressor.compress(input: item.url, output: out, settings: settings,
                                                           password: item.password) { f, msg in
                            Task { @MainActor in
                                AppModel.shared.updateProgress(id, f, msg)
                            }
                        }
                        return .success(r)
                    } catch {
                        return .failure(error)
                    }
                }.value
                guard let j = files.firstIndex(where: { $0.id == id }) else { continue }
                switch result {
                case .success(let r):
                    files[j].status = .done(r, out)
                    if sortKey == .saved { applySort() }
                case .failure(let e as PDFError) where e.kind == .encrypted:
                    files[j].status = .needsPassword
                    if passwordRequest == nil { passwordRequest = id }
                case .failure(let e):
                    files[j].status = .failed(e.localizedDescription)
                }
            }
            isProcessing = false
        }
    }

    func setProtection(_ id: FileItem.ID, pages: Set<Int>, images: Set<Int>, colorModes: [Int: ColorMode]) {
        guard let i = files.firstIndex(where: { $0.id == id }) else { return }
        files[i].protectedPages = pages
        files[i].protectedImages = images
        files[i].pageColorModes = colorModes
        if case .done = files[i].status { files[i].status = .pending }
    }

    fileprivate func updateProgress(_ id: FileItem.ID, _ f: Double, _ msg: String) {
        guard let i = files.firstIndex(where: { $0.id == id }) else { return }
        if case .working = files[i].status { files[i].status = .working(f, msg) }
    }
}
