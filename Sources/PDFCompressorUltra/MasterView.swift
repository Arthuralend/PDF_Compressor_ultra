import AppKit
import PDFCore
import PDFKit
import SwiftUI

/// Master mode: choose pages / individual images that must not be compressed.
struct MasterView: View {
    @ObservedObject var model: AppModel
    let item: AppModel.FileItem

    @State private var pdf: PDFDocument?
    @State private var pages: [PageImagesInfo] = []
    @State private var loading = true
    @State private var error: String?
    @State private var selected = 0
    @State private var protectedPages: Set<Int> = []
    @State private var protectedImages: Set<Int> = []
    @State private var pageModes: [Int: ColorMode] = [:]

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            if loading {
                ProgressView(L("Analyzing pages…")).frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error = error {
                Text(error).foregroundStyle(.red).frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let pdf = pdf {
                HStack(spacing: 0) {
                    pageList(pdf)
                        .frame(width: 190)
                    Divider()
                    pageDetail(pdf)
                }
            }
            Divider()
            footer
        }
        .frame(minWidth: 900, idealWidth: 1000, minHeight: 640, idealHeight: 760)
        .task { await load() }
    }

    // MARK: Header / footer

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(L("Master mode")).font(.headline)
                Text(item.url.lastPathComponent).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Text(L("Click an image on the page to keep it uncompressed"))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(12)
    }

    private var footer: some View {
        HStack(spacing: 10) {
            Button(L("All pages with images")) {
                protectedPages = Set(pages.filter { !$0.images.isEmpty }.map(\.index))
            }
            Button(L("Clear all")) {
                protectedPages = []
                protectedImages = []
                pageModes = [:]
            }
            Spacer()
            Text(summary).font(.callout).foregroundStyle(.secondary)
            Button(L("Cancel")) { model.masterFile = nil }
                .keyboardShortcut(.cancelAction)
            Button(L("Done")) {
                model.setProtection(item.id, pages: protectedPages, images: protectedImages, colorModes: pageModes)
                model.masterFile = nil
            }
            .keyboardShortcut(.defaultAction)
        }
        .padding(12)
    }

    private var summary: String {
        var parts: [String] = []
        if !protectedPages.isEmpty { parts.append(L("pages: %ld", protectedPages.count)) }
        if !protectedImages.isEmpty { parts.append(L("images: %ld", protectedImages.count)) }
        var text = parts.isEmpty ? L("Everything is compressed") : L("Keep uncompressed — %@", parts.joined(separator: ", "))
        if !pageModes.isEmpty { text += " · " + L("pages with own color: %ld", pageModes.count) }
        return text
    }

    // MARK: Page list

    private func pageList(_ pdf: PDFDocument) -> some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 10) {
                    ForEach(0..<pdf.pageCount, id: \.self) { i in
                        PageThumb(page: pdf.page(at: i), index: i,
                                  imageCount: i < pages.count ? pages[i].images.count : 0,
                                  isSelected: i == selected,
                                  isProtected: protectedPages.contains(i)
                                      || (i < pages.count && pages[i].images.contains { protectedImages.contains($0.objectNumber) }),
                                  mode: pageModes[i])
                            .id(i)
                            .onTapGesture { selected = i }
                    }
                }
                .padding(10)
            }
            .onChange(of: selected) { v in withAnimation { proxy.scrollTo(v) } }
        }
        .background(Color(nsColor: .underPageBackgroundColor))
    }

    // MARK: Page detail

    @ViewBuilder
    private func pageDetail(_ pdf: PDFDocument) -> some View {
        let info = selected < pages.count ? pages[selected] : PageImagesInfo(index: selected, images: [])
        VStack(spacing: 10) {
            HStack {
                Button { if selected > 0 { selected -= 1 } } label: { Image(systemName: "chevron.left") }
                    .disabled(selected == 0)
                Text(L("Page %ld of %ld", selected + 1, pdf.pageCount)).font(.callout.monospacedDigit())
                Button { if selected + 1 < pdf.pageCount { selected += 1 } } label: { Image(systemName: "chevron.right") }
                    .disabled(selected + 1 >= pdf.pageCount)
                Spacer()
                Picker(L("Color:"), selection: Binding(
                    get: { pageModes[selected] },
                    set: { pageModes[selected] = $0 })) {
                    Text(L("as in settings (%@)", model.colorMode.title.lowercased())).tag(ColorMode?.none)
                    ForEach(ColorMode.allCases) { m in Text(m.title).tag(ColorMode?.some(m)) }
                }
                .frame(width: 330)
                if info.images.isEmpty {
                    Text(L("Only text and vectors — compressed losslessly"))
                        .font(.callout)
                        .foregroundStyle(.secondary)
                } else {
                    Toggle(L("Do not compress images on this page"), isOn: Binding(
                        get: { protectedPages.contains(selected) },
                        set: { on in
                            if on { protectedPages.insert(selected) } else { protectedPages.remove(selected) }
                        }))
                    .toggleStyle(.checkbox)
                }
            }
            if let page = pdf.page(at: selected) {
                PageCanvas(page: page, images: info.images,
                           pageProtected: protectedPages.contains(selected),
                           protectedImages: protectedImages) { num in
                    if protectedImages.contains(num) { protectedImages.remove(num) } else { protectedImages.insert(num) }
                }
            }
            if !info.images.isEmpty {
                HStack(spacing: 16) {
                    legend(color: .orange, text: L("will be compressed"))
                    legend(color: .green, text: L("keep uncompressed"))
                    Spacer()
                }
                .font(.caption)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func legend(color: Color, text: String) -> some View {
        HStack(spacing: 4) {
            RoundedRectangle(cornerRadius: 2).stroke(color, lineWidth: 2).frame(width: 14, height: 10)
            Text(text).foregroundStyle(.secondary)
        }
    }

    // MARK: Loading

    private func load() async {
        protectedPages = item.protectedPages
        protectedImages = item.protectedImages
        pageModes = item.pageColorModes
        let url = item.url
        let password = item.password
        let result: Result<[PageImagesInfo], Error> = await Task.detached(priority: .userInitiated) {
            () -> Result<[PageImagesInfo], Error> in
            do { return .success(try PDFCompressor.inspect(url: url, password: password)) } catch { return .failure(error) }
        }.value
        switch result {
        case .success(let p):
            pages = p
            let doc = PDFDocument(url: url)
            if let d = doc, d.isLocked { _ = d.unlock(withPassword: password) }
            pdf = doc
            if doc == nil { error = L("Could not open the PDF for preview") }
            if let first = p.firstIndex(where: { !$0.images.isEmpty }) { selected = first }
        case .failure(let e):
            error = e.localizedDescription
        }
        loading = false
    }
}

/// Thumbnail in the page list.
private struct PageThumb: View {
    let page: PDFPage?
    let index: Int
    let imageCount: Int
    let isSelected: Bool
    let isProtected: Bool
    let mode: ColorMode?
    @State private var image: NSImage?

    var body: some View {
        VStack(spacing: 4) {
            ZStack(alignment: .topTrailing) {
                Group {
                    if let img = image {
                        Image(nsImage: img).resizable().aspectRatio(contentMode: .fit)
                    } else {
                        Rectangle().fill(Color.white).aspectRatio(0.7, contentMode: .fit)
                    }
                }
                .frame(width: 150)
                .shadow(radius: 1)
                if isProtected {
                    Image(systemName: "lock.fill")
                        .font(.caption)
                        .padding(4)
                        .background(Circle().fill(Color.green))
                        .foregroundStyle(.white)
                        .padding(4)
                }
            }
            .padding(4)
            .background(RoundedRectangle(cornerRadius: 6).stroke(isSelected ? Color.accentColor : Color.clear, lineWidth: 3))
            Text((imageCount > 0 ? L("%ld · images: %ld", index + 1, imageCount) : "\(index + 1)")
                 + (mode.map { " · \($0.title.lowercased())" } ?? ""))
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .contentShape(Rectangle())
        .task(id: index) {
            image = page?.thumbnail(of: CGSize(width: 300, height: 420), for: .mediaBox)
        }
    }
}

/// Large page render with clickable image frames.
private struct PageCanvas: View {
    let page: PDFPage
    let images: [PageImageInfo]
    let pageProtected: Bool
    let protectedImages: Set<Int>
    let toggle: (Int) -> Void

    var body: some View {
        let bounds = page.bounds(for: .mediaBox)
        let rotated = page.rotation % 180 != 0
        let size = rotated ? CGSize(width: bounds.height, height: bounds.width) : bounds.size
        let transform = page.transform(for: .mediaBox)
        GeometryReader { geo in
            let scale = min(geo.size.width / max(size.width, 1), geo.size.height / max(size.height, 1))
            let w = size.width * scale, h = size.height * scale
            ZStack(alignment: .topLeading) {
                Image(nsImage: page.thumbnail(of: CGSize(width: w * 2, height: h * 2), for: .mediaBox))
                    .resizable()
                    .frame(width: w, height: h)
                    .shadow(radius: 2)
                ForEach(images) { img in
                    let r = CGRect(x: img.x, y: img.y, width: img.width, height: img.height).applying(transform)
                    let on = pageProtected || protectedImages.contains(img.objectNumber)
                    let color: Color = on ? .green : .orange
                    Rectangle()
                        .fill(color.opacity(on ? 0.22 : 0.08))
                        .overlay(Rectangle().stroke(color, lineWidth: 2))
                        .overlay(alignment: .topLeading) {
                            Text(verbatim: "\(img.pixelWidth)×\(img.pixelHeight) · \(Int(img.ppi.rounded())) ppi" + (on ? " · " + L("keep uncompressed") : ""))
                                .font(.caption2.weight(.semibold))
                                .padding(.horizontal, 4).padding(.vertical, 2)
                                .background(color)
                                .foregroundStyle(.white)
                        }
                        .frame(width: max(8, r.width * scale), height: max(8, r.height * scale))
                        .offset(x: r.minX * scale, y: (size.height - r.maxY) * scale)
                        .onTapGesture { if !pageProtected { toggle(img.objectNumber) } }
                        .help(pageProtected ? L("The whole page is marked “keep uncompressed”") : L("Click to toggle"))
                }
            }
            .frame(width: w, height: h)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}
