import AppKit
import PDFCore
import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @ObservedObject var model: AppModel

    var body: some View {
        HStack(spacing: 0) {
            SettingsPanel(model: model)
                .frame(width: 310)
            Divider()
            FilesPanel(model: model)
                .frame(minWidth: 460)
        }
        .frame(minWidth: 800, minHeight: 600)
        .sheet(item: Binding(
            get: { model.passwordRequest.map { PasswordRequest(id: $0) } },
            set: { model.passwordRequest = $0?.id }
        )) { req in
            PasswordSheet(model: model, fileID: req.id)
        }
        .sheet(item: Binding(
            get: { model.masterFile.map { PasswordRequest(id: $0) } },
            set: { model.masterFile = $0?.id }
        )) { req in
            if let item = model.files.first(where: { $0.id == req.id }) {
                MasterView(model: model, item: item)
            }
        }
    }
}

private struct PasswordRequest: Identifiable { let id: UUID }

// MARK: - Settings

struct SettingsPanel: View {
    @ObservedObject var model: AppModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 12) {
                    Image(nsImage: NSApp.applicationIconImage)
                        .resizable()
                        .frame(width: 52, height: 52)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Fantastic PDF compressor")
                            .font(.title3.weight(.bold))
                        Text(L("PDF compression that keeps text and vectors"))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                section(L("Compression level")) {
                    VStack(spacing: 6) {
                        ForEach(CompressionPreset.allCases) { p in
                            PresetRow(preset: p, selected: model.preset == p) { model.preset = p }
                                .disabled(model.isProcessing)
                        }
                    }
                    if model.preset == .manual {
                        VStack(alignment: .leading, spacing: 10) {
                            LabeledSlider(title: L("Resolution"), value: $model.manualDPI, range: 36...600, step: 1,
                                          format: { "\(Int($0)) dpi" })
                            LabeledSlider(title: L("Quality"), value: $model.manualQuality, range: 10...100, step: 1,
                                          format: { "\(Int($0)) %" })
                        }
                        .padding(12)
                        .background(RoundedRectangle(cornerRadius: 10).fill(Color.primary.opacity(0.05)))
                        .disabled(model.isProcessing)
                    }
                }

                section(L("Color")) {
                    Picker("", selection: $model.colorMode) {
                        ForEach(ColorMode.allCases) { m in Text(m.title).tag(m) }
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                    .disabled(model.isProcessing)
                    Text(colorHint)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                section(L("Image codec")) {
                    Text(codecHint)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                section(L("Master mode")) {
                    Toggle(L("Choose pages and images that must not be compressed"), isOn: $model.masterMode)
                        .toggleStyle(.switch)
                        .disabled(model.isProcessing)
                    if model.masterMode {
                        Text(L("Each file gets a “Pages…” button: mark pages or click images that must stay as they are."))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                section(L("Options")) {
                    Toggle(L("Remove editor data and page thumbnails"), isOn: $model.removeEditorData)
                        .toggleStyle(.checkbox)
                        .disabled(model.isProcessing)
                }

                section(L("Saving")) {
                    Picker("", selection: $model.outputMode) {
                        ForEach(AppModel.OutputMode.allCases) { m in Text(m.title).tag(m) }
                    }
                    .pickerStyle(.radioGroup)
                    .labelsHidden()
                    if model.outputMode == .folder {
                        HStack {
                            Text(model.outputFolder?.path ?? L("No folder selected"))
                                .font(.caption)
                                .lineLimit(1)
                                .truncationMode(.middle)
                                .foregroundStyle(.secondary)
                            Spacer()
                            Button(L("Choose…")) { model.chooseOutputFolder() }
                        }
                    }
                    HStack {
                        Text(L("Name suffix:"))
                        TextField("_compressed", text: $model.suffix)
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 130)
                    }
                    .font(.callout)
                }
                .disabled(model.isProcessing)

                Text(L("Pages with only text and vector graphics stay electronic and are compressed losslessly. On mixed pages only the images are downsampled and recompressed."))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(18)
        }
        .background(Color(nsColor: .windowBackgroundColor))
    }

    private var colorHint: String {
        switch model.colorMode {
        case .color:
            return L("Colors are not changed.")
        case .grayscale:
            return L("Images, text and vector graphics become gray. Images get about 20–35% smaller.")
        case .bilevel:
            return L("All images → black & white 1-bit, 300 dpi, JBIG2 / CCITT G4 (text scans get 5–20× smaller). Photos become black & white too — for pages with photos choose “Grayscale” or “Color” in master mode.")
        }
    }

    private var codecHint: String {
        model.jpegliBuiltIn
            ? L("JPEGli is a modern JPEG encoder from Google: 25–35% smaller at the same quality, opens in any app.")
            : L("JPEGli is not built into this version — the system JPEG encoder is used.")
    }

    @ViewBuilder
    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title.uppercased())
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            content()
        }
    }
}

struct PresetRow: View {
    let preset: CompressionPreset
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: selected ? "largecircle.fill.circle" : "circle")
                    .foregroundStyle(selected ? Color.accentColor : Color.secondary)
                VStack(alignment: .leading, spacing: 1) {
                    Text(preset.title).font(.callout.weight(selected ? .semibold : .regular))
                    Text(detail).font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                if let v = preset.values {
                    Text("\(v.dpi)")
                        .font(.system(.caption, design: .rounded).weight(.semibold))
                        .padding(.horizontal, 6).padding(.vertical, 2)
                        .background(Capsule().fill(Color.primary.opacity(0.08)))
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .contentShape(Rectangle())
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(selected ? Color.accentColor.opacity(0.14) : Color.clear)
            )
        }
        .buttonStyle(.plain)
    }

    private var detail: String {
        if let v = preset.values { return L("%ld dpi · quality %ld%%", v.dpi, v.quality) }
        return L("Your own resolution and quality")
    }
}

struct LabeledSlider: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double
    let format: (Double) -> String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(title).font(.callout)
                Spacer()
                Text(format(value)).font(.callout.monospacedDigit()).foregroundStyle(.secondary)
            }
            Slider(value: $value, in: range, step: step)
        }
    }
}

// MARK: - Files

struct FilesPanel: View {
    @ObservedObject var model: AppModel
    @State private var dropTargeted = false

    var body: some View {
        VStack(spacing: 0) {
            if model.files.isEmpty {
                dropZone
            } else {
                sortBar
                Divider()
                List {
                    ForEach(model.files) { item in
                        FileRow(model: model, item: item)
                    }
                    .onMove { from, to in model.move(from: from, to: to) }
                }
                .listStyle(.inset(alternatesRowBackgrounds: true))
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(Color.accentColor, lineWidth: dropTargeted ? 3 : 0)
                )
            }
            Divider()
            bottomBar
        }
        .onDrop(of: [UTType.fileURL], isTargeted: $dropTargeted) { providers in
            loadDropped(providers)
            return true
        }
    }

    private var dropZone: some View {
        Button(action: { model.openPanel() }) {
            VStack(spacing: 14) {
                Image(systemName: "arrow.down.doc")
                    .font(.system(size: 54, weight: .light))
                    .foregroundStyle(dropTargeted ? Color.accentColor : Color.secondary)
                Text(L("Drop PDF files or folders here"))
                    .font(.title3.weight(.medium))
                Text(L("or click to choose"))
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [8, 6]))
                    .foregroundStyle(dropTargeted ? Color.accentColor : Color.secondary.opacity(0.5))
                    .padding(24)
            )
        }
        .buttonStyle(.plain)
    }

    private var sortBar: some View {
        HStack(spacing: 10) {
            Text(L("Files: %ld · %@", model.files.count, bytes(model.files.reduce(0) { $0 + $1.originalSize })))
                .font(.callout)
                .foregroundStyle(.secondary)
            Spacer()
            Picker(L("Sort:"), selection: $model.sortKey) {
                ForEach(AppModel.SortKey.allCases) { k in Text(k.title).tag(k) }
            }
            .pickerStyle(.menu)
            .fixedSize()
            Button {
                model.sortAscending.toggle()
            } label: {
                Image(systemName: model.sortAscending ? "arrow.up" : "arrow.down")
            }
            .help(model.sortAscending ? L("Ascending (click for descending)") : L("Descending (click for ascending)"))
            .disabled(model.sortKey == .manual)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
    }

    private var bottomBar: some View {
        HStack(spacing: 12) {
            Button { model.openPanel() } label: { Label(L("Add…"), systemImage: "plus") }
                .disabled(model.isProcessing)
            Button(L("Clear")) { model.clear() }
                .disabled(model.isProcessing || model.files.isEmpty)
            Spacer()
            if model.totalOriginal > 0 {
                let saved = 1 - Double(model.totalCompressed) / Double(max(1, model.totalOriginal))
                Text("\(bytes(model.totalOriginal)) → \(bytes(model.totalCompressed))  (−\(Int((saved * 100).rounded()))%)")
                    .font(.callout.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            if model.isProcessing {
                ProgressView().controlSize(.small)
            }
            Button {
                model.compressAll()
            } label: {
                Text(L("Compress")).frame(minWidth: 90)
            }
            .keyboardShortcut(.defaultAction)
            .controlSize(.large)
            .disabled(model.isProcessing || !hasPending)
        }
        .padding(12)
    }

    private var hasPending: Bool {
        model.files.contains {
            switch $0.status {
            case .pending, .failed: return true
            default: return false
            }
        }
    }

    private func loadDropped(_ providers: [NSItemProvider]) {
        for p in providers {
            _ = p.loadObject(ofClass: URL.self) { url, _ in
                if let url = url {
                    Task { @MainActor in AppModel.shared.add(urls: [url]) }
                }
            }
        }
    }
}

func bytes(_ n: Int) -> String {
    let f = ByteCountFormatter()
    f.countStyle = .file
    return f.string(fromByteCount: Int64(n))
}

struct FileRow: View {
    @ObservedObject var model: AppModel
    let item: AppModel.FileItem

    var body: some View {
        HStack(spacing: 12) {
            Image(nsImage: NSWorkspace.shared.icon(forFile: item.url.path))
                .resizable()
                .frame(width: 32, height: 32)
            VStack(alignment: .leading, spacing: 4) {
                Text(item.url.lastPathComponent)
                    .lineLimit(1)
                    .truncationMode(.middle)
                status
            }
            Spacer()
            trailing
        }
        .padding(.vertical, 4)
        .contextMenu {
            Button(L("Show original in Finder")) { model.reveal(item.url) }
            if case .done(_, let out) = item.status {
                Button(L("Show result in Finder")) { model.reveal(out) }
            }
            Divider()
            Button(L("Remove from list")) { model.remove(item.id) }
        }
    }

    @ViewBuilder private var status: some View {
        switch item.status {
        case .pending:
            Text(L("%@ · waiting", bytes(item.originalSize))).font(.caption).foregroundStyle(.secondary)
        case .working(let f, let msg):
            VStack(alignment: .leading, spacing: 2) {
                ProgressView(value: f).progressViewStyle(.linear)
                Text(msg).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
            }
        case .done(let r, _):
            VStack(alignment: .leading, spacing: 1) {
                Text("\(bytes(r.originalSize)) → \(bytes(r.compressedSize))")
                    .font(.caption.monospacedDigit())
                Text(detail(r))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
        case .failed(let msg):
            Text(msg).font(.caption).foregroundStyle(.red).lineLimit(2)
        case .needsPassword:
            Text(L("The document is password protected")).font(.caption).foregroundStyle(.orange)
        }
    }

    private func detail(_ r: CompressionReport) -> String {
        if r.keptOriginal { return L("The file is already optimal — a copy of the original was saved") }
        var parts = [L("pages: %ld", r.pageCount)]
        if r.imagesFound > 0 {
            parts.append(L("images recompressed: %ld of %ld", r.imagesRecompressed, r.imagesFound))
        } else {
            parts.append(L("no images — lossless compression"))
        }
        if r.imagesDownsampled > 0 { parts.append(L("resolution reduced: %ld", r.imagesDownsampled)) }
        if r.imagesToBilevel > 0 { parts.append(L("B&W 1-bit: %ld", r.imagesToBilevel)) }
        if r.imagesToGray > 0 { parts.append(L("to gray: %ld", r.imagesToGray)) }
        if let n = r.codecNote { parts.append(n) }
        return parts.joined(separator: " · ")
    }

    @ViewBuilder private var trailing: some View {
        HStack(spacing: 8) {
            if model.masterMode {
                Button {
                    model.masterFile = item.id
                } label: {
                    Label(item.protectedCount > 0 ? L("Pages (%ld)", item.protectedCount) : L("Pages…"),
                          systemImage: "rectangle.and.hand.point.up.left")
                }
                .disabled(model.isProcessing)
            }
            statusTrailing
        }
    }

    @ViewBuilder private var statusTrailing: some View {
        switch item.status {
        case .done(let r, let out):
            HStack(spacing: 8) {
                Text(r.savedFraction > 0 ? "−\(Int((r.savedFraction * 100).rounded()))%" : "0%")
                    .font(.system(.title3, design: .rounded).weight(.bold))
                    .foregroundStyle(r.savedFraction > 0.01 ? Color.green : Color.secondary)
                if !r.imageLog.isEmpty {
                    ImageReportButton(report: r)
                }
                Button { model.reveal(out) } label: { Image(systemName: "magnifyingglass") }
                    .buttonStyle(.borderless)
                    .help(L("Show in Finder"))
            }
        case .needsPassword:
            Button(L("Enter password…")) { model.passwordRequest = item.id }
        case .working:
            EmptyView()
        default:
            Button { model.remove(item.id) } label: { Image(systemName: "xmark.circle.fill") }
                .buttonStyle(.borderless)
                .foregroundStyle(.secondary)
                .disabled(model.isProcessing)
        }
    }
}

struct PasswordSheet: View {
    @ObservedObject var model: AppModel
    let fileID: UUID
    @State private var password = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label(L("The document is password protected"), systemImage: "lock.fill").font(.headline)
            Text(model.files.first(where: { $0.id == fileID })?.url.lastPathComponent ?? "")
                .foregroundStyle(.secondary)
            SecureField(L("Password"), text: $password)
                .textFieldStyle(.roundedBorder)
                .onSubmit { submit() }
            Text(L("The compressed file will be saved without a password."))
                .font(.caption)
                .foregroundStyle(.secondary)
            HStack {
                Spacer()
                Button(L("Cancel")) { model.passwordRequest = nil }
                    .keyboardShortcut(.cancelAction)
                Button(L("Open")) { submit() }
                    .keyboardShortcut(.defaultAction)
                    .disabled(password.isEmpty)
            }
        }
        .padding(20)
        .frame(width: 380)
    }

    private func submit() {
        guard !password.isEmpty else { return }
        model.submitPassword(password, for: fileID)
    }
}

struct ImageReportButton: View {
    let report: CompressionReport
    @State private var shown = false

    var body: some View {
        Button { shown.toggle() } label: { Image(systemName: "info.circle") }
            .buttonStyle(.borderless)
            .help(L("Image report"))
            .popover(isPresented: $shown, arrowEdge: .bottom) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(L("Images: %ld, recompressed %ld, downsampled %ld", report.imagesFound, report.imagesRecompressed, report.imagesDownsampled))
                        .font(.headline)
                    if !report.skipped.isEmpty {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(L("Left unchanged:")).font(.subheadline.weight(.semibold))
                            ForEach(report.skipped.sorted(by: { $0.value > $1.value }), id: \.key) { k, v in
                                Text(verbatim: "\(v) × \(k)").font(.caption)
                            }
                        }
                    }
                    Divider()
                    ScrollView {
                        Text(report.imageLog.joined(separator: "\n"))
                            .font(.system(.caption, design: .monospaced))
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .frame(height: 260)
                    Button(L("Copy report")) {
                        NSPasteboard.general.clearContents()
                        NSPasteboard.general.setString(report.imageLog.joined(separator: "\n"), forType: .string)
                    }
                }
                .padding(14)
                .frame(width: 520)
            }
    }
}
