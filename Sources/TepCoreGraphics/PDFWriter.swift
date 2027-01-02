// Writes PDF files, for a CGContext that has pages in place of pixels. In plain Swift, as no system but Apple's has a
// writer that all could share.

import Foundation
#if canImport(Darwin)
import CoreGraphics // for its points and transforms
#endif

#if !(os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS))
public typealias CFMutableData = NSMutableData
public typealias CFURL = URL
public typealias CFString = String
public typealias CFDictionary = [AnyHashable: Any]
#endif

public let kCGPDFContextTitle = "kCGPDFContextTitle"
public let kCGPDFContextAuthor = "kCGPDFContextAuthor"
public let kCGPDFContextSubject = "kCGPDFContextSubject"
public let kCGPDFContextCreator = "kCGPDFContextCreator"
public let kCGPDFContextKeywords = "kCGPDFContextKeywords"

/// Where a PDF goes.
public final class CGDataConsumer: @unchecked Sendable {
    let write: (Data) -> Void

    /// At the end of `data`.
    public init?(data: NSMutableData) { write = { data.append($0) } }

    /// `nil` if no file can be there.
    public init?(url: URL) {
        guard url.isFileURL, FileManager.default.createFile(atPath: url.path, contents: nil) else { return nil }
        write = { try? $0.write(to: url) }
    }
}

final class PDFWriter {
    private struct State {
        var fill = [0.0, 0, 0, 1], stroke = [0.0, 0, 0, 1]
        var alpha = 1.0, lineWidth = 1.0
        var cap = CGLineCap.butt, join = CGLineJoin.miter
        var dash: [Double] = [], dashPhase = 0.0
        var transform = CGAffineTransform.identity
    }

    private let mediaBox: CGRect
    private let write: (Data) -> Void
    private var isClosed = false
    /// The first three are the catalog, the list of pages and what the pages use.
    private var objects: [Data] = [Data(), Data(), Data()]
    private var pages: [Int] = []
    private var info = ""
    private var page: (content: String, box: CGRect)?
    private var state = State(), saved: [State] = []
    /// Points are in the page's own units already, as the transform may change while a path grows.
    private var path = "", start = CGPoint.zero, last = CGPoint.zero
    private var images: [UInt64: Int] = [:]
    private var opacities: [String: String] = [:]
    /// The names of the fonts used, each with the one it has here.
    private var fonts: [String: String] = [:]

    init(mediaBox: CGRect, info given: [AnyHashable: Any]?, write: @escaping (Data) -> Void) {
        (self.mediaBox, self.write) = (mediaBox, write)
        for (key, name) in [
            (kCGPDFContextTitle, "Title"), (kCGPDFContextAuthor, "Author"), (kCGPDFContextSubject, "Subject"),
            (kCGPDFContextCreator, "Creator"), (kCGPDFContextKeywords, "Keywords"),
        ] {
            if let text = given?[key] as? String { info += "/\(name) \(Self.string(text)) " }
        }
    }

    /// As on Apple, letting go of the context ends the file too.
    deinit { close() }

    // MARK: The file

    func beginPage(_ box: CGRect?) {
        endPage()
        page = ("", box ?? mediaBox)
        (state, saved, path) = (State(), [], "")
    }

    func endPage() {
        guard let page else { return }
        self.page = nil
        let content = stream("", Data((page.content + String(repeating: "Q\n", count: saved.count)).utf8))
        let box = page.box
        pages.append(add("<< /Type /Page /Parent 2 0 R /Resources 3 0 R /MediaBox [\(Self.list(box.minX, box.minY, box.maxX, box.maxY))] /Contents \(content) 0 R >>"))
    }

    func close() {
        guard !isClosed else { return }
        endPage()
        isClosed = true
        objects[0] = Data("<< /Type /Catalog /Pages 2 0 R >>".utf8)
        objects[1] = Data("<< /Type /Pages /Count \(pages.count) /Kids [\(pages.map { "\($0) 0 R" }.joined(separator: " "))] >>".utf8)
        let pictures = images.values.sorted().map { "/I\($0) \($0) 0 R" }.joined(separator: " ")
        let states = opacities.sorted { $0.value < $1.value }.map { "/\($0.value) << \($0.key) >>" }.joined(separator: " ")
        let letters = fonts.sorted { $0.value < $1.value }.map { name, key in
            "/\(key) << /Type /Font /Subtype /Type1 /BaseFont /\(name) \(name == "Symbol" ? "" : "/Encoding /WinAnsiEncoding ")>>"
        }.joined(separator: " ")
        objects[2] = Data("<< /XObject << \(pictures) >> /ExtGState << \(states) >> /Font << \(letters) >> >>".utf8)
        let about = info.isEmpty ? "" : " /Info \(add("<< \(info)>>")) 0 R"

        // The bytes after the version say that the file isn't text.
        var file = Data("%PDF-1.4\n%".utf8) + Data([0xE2, 0xE3, 0xCF, 0xD3, 0x0A])
        var table = "xref\n0 \(objects.count + 1)\n0000000000 65535 f \n"
        for (index, object) in objects.enumerated() {
            let start = String(file.count)
            table += String(repeating: "0", count: max(10 - start.count, 0)) + start + " 00000 n \n"
            file += Data("\(index + 1) 0 obj\n".utf8) + object + Data("\nendobj\n".utf8)
        }
        let start = file.count
        file += Data("\(table)trailer\n<< /Size \(objects.count + 1) /Root 1 0 R\(about) >>\nstartxref\n\(start)\n%%EOF\n".utf8)
        write(file)
    }

    private func add(_ object: String) -> Int { add(Data(object.utf8)) }
    private func add(_ object: Data) -> Int {
        objects.append(object)
        return objects.count
    }

    private func stream(_ entries: String, _ data: Data) -> Int {
        let packed = Data(TepDeflate.zlib([UInt8](data)))
        return add(Data("<< \(entries)/Filter /FlateDecode /Length \(packed.count) >>\nstream\n".utf8) + packed + Data("\nendstream".utf8))
    }

    /// PDF knows no exponents.
    private static func number(_ value: CGFloat) -> String {
        let value = Double(value)
        guard value.isFinite else { return "0" }
        let rounded = (min(max(value, -1e9), 1e9) * 1000).rounded() / 1000
        return rounded == rounded.rounded() ? "\(Int(rounded))" : "\(rounded)"
    }
    private static func list(_ values: CGFloat...) -> String { values.map(number).joined(separator: " ") }

    private static func string(_ text: String) -> String {
        "<FEFF" + text.utf16.map { String(UInt32($0) + 0x10000, radix: 16).dropFirst() }.joined() + ">"
    }

    private func put(_ line: String) { page?.content += line + "\n" }

    // MARK: State

    func save() {
        saved.append(state)
        put("q")
    }

    func restore() {
        guard let before = saved.popLast() else { return }
        state = before
        put("Q")
    }

    var transform: CGAffineTransform { state.transform }
    func concatenate(_ transform: CGAffineTransform) { state.transform = transform.concatenating(state.transform) }
    func setAlpha(_ alpha: Double) { state.alpha = alpha }
    func setLineWidth(_ width: Double) { state.lineWidth = width }
    func setCap(_ cap: CGLineCap) { state.cap = cap }
    func setJoin(_ join: CGLineJoin) { state.join = join }
    func setDash(_ lengths: [Double], phase: Double) { (state.dash, state.dashPhase) = (lengths, phase) }
    func setFill(_ color: [Double]) { state.fill = color }
    func setStroke(_ color: [Double]) { state.stroke = color }

    // MARK: Paths

    private func at(_ point: CGPoint) -> String {
        let point = point.applying(state.transform)
        return Self.list(point.x, point.y)
    }

    var currentPoint: CGPoint { last }

    func move(to point: CGPoint) {
        path += "\(at(point)) m\n"
        (start, last) = (point, point)
    }

    func line(to point: CGPoint) {
        guard !path.isEmpty else { return move(to: point) }
        path += "\(at(point)) l\n"
        last = point
    }

    func curve(to point: CGPoint, _ first: CGPoint, _ second: CGPoint) {
        if path.isEmpty { move(to: first) }
        path += "\(at(first)) \(at(second)) \(at(point)) c\n"
        last = point
    }

    func closePath() {
        guard !path.isEmpty else { return }
        path += "h\n"
        last = start
    }

    func rect(_ rect: CGRect) {
        move(to: CGPoint(x: rect.minX, y: rect.minY))
        line(to: CGPoint(x: rect.maxX, y: rect.minY))
        line(to: CGPoint(x: rect.maxX, y: rect.maxY))
        line(to: CGPoint(x: rect.minX, y: rect.maxY))
        closePath()
    }

    func ellipse(in rect: CGRect) {
        // How far the handles of a quarter of a circle are out, for a radius of 1.
        let x = rect.width / 2, y = rect.height / 2, k = 0.5523
        func corner(_ dx: CGFloat, _ dy: CGFloat) -> CGPoint { CGPoint(x: rect.midX + dx * x, y: rect.midY + dy * y) }
        move(to: corner(1, 0))
        curve(to: corner(0, 1), corner(1, k), corner(k, 1))
        curve(to: corner(-1, 0), corner(-k, 1), corner(-1, k))
        curve(to: corner(0, -1), corner(-1, -k), corner(-k, -1))
        curve(to: corner(1, 0), corner(k, -1), corner(1, -k))
        closePath()
    }

    enum Painting: String { case fill = "f", evenOddFill = "f*", stroke = "S", fillAndStroke = "B", evenOddFillAndStroke = "B*" }

    func dropPath() { path = "" }

    func paint(_ painting: Painting) {
        defer { path = "" }
        guard !path.isEmpty else { return }
        useColors()
        if ![.fill, .evenOddFill].contains(painting) {
            // A width has no direction here, so an uneven scale gives the one between.
            let it = state.transform, scale = abs(it.a * it.d - it.b * it.c).squareRoot()
            let dash = state.dash.map { Self.number(CGFloat($0) * scale) }.joined(separator: " ")
            put("\(Self.number(CGFloat(state.lineWidth) * scale)) w \(state.cap.rawValue) J \(state.join.rawValue) j [\(dash)] \(Self.number(CGFloat(state.dashPhase) * scale)) d")
        }
        put(path + painting.rawValue)
    }

    func clip(evenOdd: Bool) {
        defer { path = "" }
        put(path.isEmpty ? "0 0 0 0 re W n" : path + (evenOdd ? "W* n" : "W n"))
    }

    private func useColors() {
        let fill = state.fill.map { CGFloat($0) }, stroke = state.stroke.map { CGFloat($0) }
        put("\(Self.list(fill[0], fill[1], fill[2])) rg \(Self.list(stroke[0], stroke[1], stroke[2])) RG")
        use(fill: state.fill[3] * state.alpha, stroke: state.stroke[3] * state.alpha)
    }

    private func use(fill: Double, stroke: Double) {
        let key = "/ca \(Self.number(CGFloat(fill))) /CA \(Self.number(CGFloat(stroke)))"
        let name = opacities[key] ?? "G\(opacities.count + 1)"
        opacities[key] = name
        put("/\(name) gs")
    }

    // MARK: Text

    /// From `origin`, on the baseline. Where y grows downwards, the letters are turned to stand upright.
    func draw(_ codes: [UInt8], font: String, size: CGFloat, spacing: CGFloat, at origin: CGPoint, isFlipped: Bool) {
        guard page != nil, !codes.isEmpty else { return }
        let key = fonts[font] ?? "F\(fonts.count + 1)"
        fonts[font] = key
        useColors()
        let it = CGAffineTransform(a: 1, b: 0, c: 0, d: isFlipped ? -1 : 1, tx: origin.x, ty: origin.y).concatenating(state.transform)
        let text = codes.map { String(UInt32($0) + 0x100, radix: 16).dropFirst() }.joined()
        put("BT /\(key) \(Self.number(size)) Tf \(Self.number(spacing)) Tc \(Self.list(it.a, it.b, it.c, it.d, it.tx, it.ty)) Tm <\(text)> Tj ET")
    }

    // MARK: Pictures

    func draw(_ image: CGImage, in rect: CGRect) {
        guard page != nil else { return }
        let id = images[image.encodingCache.number] ?? add(image)
        images[image.encodingCache.number] = id
        let it = CGAffineTransform(a: rect.width, b: 0, c: 0, d: rect.height, tx: rect.minX, ty: rect.minY).concatenating(state.transform)
        put("q")
        use(fill: state.alpha, stroke: state.alpha)
        put("\(Self.list(it.a, it.b, it.c, it.d, it.tx, it.ty)) cm /I\(id) Do Q")
    }

    private func add(_ image: CGImage) -> Int {
        let pixels = [UInt8](image.rgbaData), count = min(image.width * image.height, pixels.count / 4)
        var colors = [UInt8](), opacity = [UInt8]()
        colors.reserveCapacity(count * 3)
        opacity.reserveCapacity(count)
        for index in 0..<count {
            let alpha = pixels[index * 4 + 3]
            opacity.append(alpha)
            for channel in 0..<3 {
                let value = pixels[index * 4 + channel]
                colors.append(image.isPremultipliedAlpha && alpha > 0 ? UInt8(min(Int(value) * 255 / Int(alpha), 255)) : value)
            }
        }
        let size = "/Type /XObject /Subtype /Image /Width \(image.width) /Height \(image.height) /BitsPerComponent 8 "
        let mask = opacity.allSatisfy { $0 == 255 } ? "" : "/SMask \(stream(size + "/ColorSpace /DeviceGray ", Data(opacity))) 0 R "
        return stream(size + "/ColorSpace /DeviceRGB \(mask)", Data(colors))
    }
}
