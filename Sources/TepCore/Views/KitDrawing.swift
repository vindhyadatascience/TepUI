#if !canImport(Darwin)
import Foundation

// Drawing as UIKit and AppKit do it: into the context that is the current one, mostly a page of a PDF. Text is set in
// the fonts that every PDF reader has, so it measures a little differently from text on the screen.

// MARK: - The current context

/// UIKit's measures go down from the top, those of AppKit and of a `CGContext` up from the bottom.
private struct DrawingPlace {
    var context: CGContext
    var isFlipped: Bool

    private static let key = "dev.tepui.drawing"
    /// Of this thread, as on Apple. The last one is the current one.
    static var all: [DrawingPlace] {
        get { Thread.current.threadDictionary[key] as? [DrawingPlace] ?? [] }
        set { Thread.current.threadDictionary[key] = newValue }
    }
}

public func UIGraphicsGetCurrentContext() -> CGContext? { DrawingPlace.all.last?.context }
public func UIGraphicsPushContext(_ context: CGContext) { DrawingPlace.all.append(DrawingPlace(context: context, isFlipped: true)) }
public func UIGraphicsPopContext() { _ = DrawingPlace.all.popLast() }

public final class NSGraphicsContext {
    public let cgContext: CGContext
    public let isFlipped: Bool

    public init(cgContext: CGContext, flipped: Bool) { (self.cgContext, isFlipped) = (cgContext, flipped) }

    public static var current: NSGraphicsContext? {
        get { DrawingPlace.all.last.map { NSGraphicsContext(cgContext: $0.context, flipped: $0.isFlipped) } }
        set {
            _ = DrawingPlace.all.popLast()
            if let newValue { DrawingPlace.all.append(DrawingPlace(context: newValue.cgContext, isFlipped: newValue.isFlipped)) }
        }
    }

    /// Also keeps which context is the current one.
    public static func saveGraphicsState() {
        guard let last = DrawingPlace.all.last else { return }
        last.context.saveGState()
        DrawingPlace.all.append(last)
    }

    public static func restoreGraphicsState() {
        guard DrawingPlace.all.count > 1 else { return DrawingPlace.all = [] }
        DrawingPlace.all.removeLast()
        DrawingPlace.all.last?.context.restoreGState()
    }
}

// MARK: - PDF files

private let letter = CGRect(x: 0, y: 0, width: 612, height: 792)

/// Begins a page whose measures go down from the top.
private func beginPage(_ bounds: CGRect, in context: CGContext) {
    withUnsafePointer(to: bounds) { context.beginPage(mediaBox: $0) }
    context.translateBy(x: 0, y: bounds.maxY + bounds.minY)
    context.scaleBy(x: 1, y: -1)
}

private let pdfBoundsKey = "dev.tepui.pdf"

private func beginPDF(_ consumer: CGDataConsumer?, _ bounds: CGRect, _ info: [AnyHashable: Any]?) -> Bool {
    let bounds = bounds.isEmpty ? letter : bounds
    guard let consumer, let context = withUnsafePointer(to: bounds, { CGContext(consumer: consumer, mediaBox: $0, info) }) else { return false }
    Thread.current.threadDictionary[pdfBoundsKey] = bounds
    UIGraphicsPushContext(context)
    return true
}

public func UIGraphicsBeginPDFContextToData(_ data: NSMutableData, _ bounds: CGRect, _ documentInfo: [AnyHashable: Any]?) {
    _ = beginPDF(CGDataConsumer(data: data), bounds, documentInfo)
}

@discardableResult
public func UIGraphicsBeginPDFContextToFile(_ path: String, _ bounds: CGRect, _ documentInfo: [AnyHashable: Any]?) -> Bool {
    beginPDF(CGDataConsumer(url: URL(fileURLWithPath: path)), bounds, documentInfo)
}

public func UIGraphicsGetPDFContextBounds() -> CGRect { Thread.current.threadDictionary[pdfBoundsKey] as? CGRect ?? .zero }

public func UIGraphicsBeginPDFPage() { UIGraphicsBeginPDFPageWithInfo(UIGraphicsGetPDFContextBounds(), nil) }

public func UIGraphicsBeginPDFPageWithInfo(_ bounds: CGRect, _ pageInfo: [AnyHashable: Any]?) {
    guard let context = UIGraphicsGetCurrentContext(), context.isPDF else { return }
    beginPage(bounds.isEmpty ? UIGraphicsGetPDFContextBounds() : bounds, in: context)
}

public func UIGraphicsEndPDFContext() {
    guard let context = UIGraphicsGetCurrentContext(), context.isPDF else { return }
    context.closePDF()
    UIGraphicsPopContext()
}

public class UIGraphicsRendererFormat {
    public required init() {}
    public class func `default`() -> Self { Self() }
}

public final class UIGraphicsPDFRendererFormat: UIGraphicsRendererFormat {
    public var documentInfo: [String: Any] = [:]
}

public final class UIGraphicsPDFRendererContext {
    public let cgContext: CGContext
    public let format: UIGraphicsPDFRendererFormat
    private let bounds: CGRect
    public private(set) var pdfContextBounds: CGRect

    fileprivate init(_ context: CGContext, _ format: UIGraphicsPDFRendererFormat, _ bounds: CGRect) {
        (cgContext, self.format, self.bounds, pdfContextBounds) = (context, format, bounds, bounds)
    }

    public func beginPage() { beginPage(withBounds: bounds, pageInfo: [:]) }

    public func beginPage(withBounds bounds: CGRect, pageInfo: [String: Any]) {
        pdfContextBounds = bounds
        TepCore.beginPage(bounds, in: cgContext)
    }

    public func fill(_ rect: CGRect) { cgContext.fill(rect) }
    public func stroke(_ rect: CGRect) { cgContext.stroke(rect) }
    public func clip(to rect: CGRect) { cgContext.clip(to: rect) }
}

public final class UIGraphicsPDFRenderer {
    public let format: UIGraphicsPDFRendererFormat
    private let bounds: CGRect

    public init(bounds: CGRect, format: UIGraphicsPDFRendererFormat = .init()) { (self.bounds, self.format) = (bounds, format) }

    public func pdfData(actions: (UIGraphicsPDFRendererContext) -> Void) -> Data {
        let data = NSMutableData()
        if let consumer = CGDataConsumer(data: data) { write(to: consumer, actions) }
        return Data(referencing: data)
    }

    public func writePDF(to url: URL, withActions actions: (UIGraphicsPDFRendererContext) -> Void) throws {
        try pdfData(actions: actions).write(to: url)
    }

    private func write(to consumer: CGDataConsumer, _ actions: (UIGraphicsPDFRendererContext) -> Void) {
        guard let context = withUnsafePointer(to: bounds, { CGContext(consumer: consumer, mediaBox: $0, format.documentInfo) }) else { return }
        UIGraphicsPushContext(context)
        defer { UIGraphicsPopContext() }
        actions(UIGraphicsPDFRendererContext(context, format, bounds))
        context.closePDF()
    }
}

// MARK: - Shapes, colors and pictures

public func UIRectFill(_ rect: CGRect) { UIGraphicsGetCurrentContext()?.fill(rect) }
/// A frame one point wide, inside the rectangle.
public func UIRectFrame(_ rect: CGRect) {
    guard let context = UIGraphicsGetCurrentContext() else { return }
    context.addRect(rect)
    context.addRect(rect.insetBy(dx: 1, dy: 1))
    context.fillPath(using: .evenOdd)
}

public extension UIColor {
    /// As in light mode.
    var cgColor: CGColor {
        CGColor(srgbRed: CGFloat(colorValue.red), green: CGFloat(colorValue.green), blue: CGFloat(colorValue.blue), alpha: CGFloat(colorValue.opacity))
    }
    func setFill() { UIGraphicsGetCurrentContext()?.setFillColor(cgColor) }
    func setStroke() { UIGraphicsGetCurrentContext()?.setStrokeColor(cgColor) }
    func set() {
        setFill()
        setStroke()
    }
}

public extension NSColor {
    func setFill() { UIGraphicsGetCurrentContext()?.setFillColor(cgColor) }
    func setStroke() { UIGraphicsGetCurrentContext()?.setStrokeColor(cgColor) }
    func set() {
        setFill()
        setStroke()
    }
}

public extension UIBezierPath {
    func fill() { path.draw(lineWidth, usesEvenOddFillRule ? .eoFill : .fill) }
    func stroke() { path.draw(lineWidth, .stroke) }
    func addClip() {
        guard let context = UIGraphicsGetCurrentContext() else { return }
        path.add(to: context)
        context.clip(using: usesEvenOddFillRule ? .evenOdd : .winding)
    }
}

public extension NSBezierPath {
    func fill() { path.draw(lineWidth, .fill) }
    func stroke() { path.draw(lineWidth, .stroke) }
    func addClip() {
        guard let context = UIGraphicsGetCurrentContext() else { return }
        path.add(to: context)
        context.clip()
    }
}

private extension Path {
    nonisolated func add(to context: CGContext) {
        forEach { element in
            switch element {
            case .move(let point): context.move(to: point)
            case .line(let point): context.addLine(to: point)
            case .quadCurve(let point, let control): context.addQuadCurve(to: point, control: control)
            case .curve(let point, let first, let second): context.addCurve(to: point, control1: first, control2: second)
            case .closeSubpath: context.closePath()
            }
        }
    }

    nonisolated func draw(_ lineWidth: CGFloat, _ mode: CGPathDrawingMode) {
        guard let context = UIGraphicsGetCurrentContext() else { return }
        context.saveGState()
        context.setLineWidth(lineWidth)
        add(to: context)
        context.drawPath(using: mode)
        context.restoreGState()
    }
}

private func draw(_ image: CGImage?, in rect: CGRect) {
    guard let image, let place = DrawingPlace.all.last else { return }
    guard place.isFlipped else { return place.context.draw(image, in: rect) }
    place.context.saveGState()
    place.context.translateBy(x: 0, y: rect.minY + rect.maxY)
    place.context.scaleBy(x: 1, y: -1)
    place.context.draw(image, in: rect)
    place.context.restoreGState()
}

public extension UIImage {
    /// A picture made of pixels, such as one from `UIImage(cgImage:)`.
    func draw(in rect: CGRect) { TepCore.draw(cgImage, in: rect) }
    func draw(at point: CGPoint) { draw(in: CGRect(origin: point, size: size)) }
}

public extension NSImage {
    /// A picture made of pixels, such as one from `NSImage(cgImage:size:)`.
    func draw(in rect: CGRect) { TepCore.draw(cgImage(forProposedRect: nil, context: nil, hints: nil), in: rect) }
}

// MARK: - Text

/// How high a line is for each point of the font's size, as in Apple's system font.
private let ascent: CGFloat = 0.952, descent: CGFloat = 0.241

public extension UIFont {
    var ascender: CGFloat { pointSize * ascent }
    var descender: CGFloat { -pointSize * descent }
    var lineHeight: CGFloat { pointSize * (ascent + descent) }
}

public extension NSFont {
    var ascender: CGFloat { pointSize * ascent }
    var descender: CGFloat { -pointSize * descent }
}

public struct NSStringDrawingOptions: OptionSet, Sendable {
    public let rawValue: Int
    public init(rawValue: Int) { self.rawValue = rawValue }
    public static let usesLineFragmentOrigin = Self(rawValue: 1)
    public static let usesFontLeading = Self(rawValue: 2)
    public static let usesDeviceMetrics = Self(rawValue: 8)
    public static let truncatesLastVisibleLine = Self(rawValue: 32)
}

public final class NSStringDrawingContext {
    public init() {}
}

/// Text in lines.
private struct TextLines {
    struct Style {
        var font = TepPDFFont(family: .sans, isBold: false, isItalic: false)
        var size: CGFloat = 12
        var color = CGColor(srgbRed: 0, green: 0, blue: 0, alpha: 1)
        var background: CGColor?
        var spacing: CGFloat = 0, rise: CGFloat = 0
        var isUnderlined = false, isStruck = false
        var paragraph = NSParagraphStyle()

        init(_ attributes: [NSAttributedString.Key: Any]) {
            func number(_ key: NSAttributedString.Key) -> CGFloat {
                switch attributes[key] {
                case let value as CGFloat: value
                case let value as Double: CGFloat(value)
                case let value as Int: CGFloat(value)
                case let value as NSNumber: CGFloat(value.doubleValue)
                default: 0
                }
            }
            func color(_ key: NSAttributedString.Key) -> CGColor? { (attributes[key] as? UIColor)?.cgColor ?? (attributes[key] as? NSColor)?.cgColor }
            func family(_ design: Font.Design) -> TepPDFFont.Family { design == .monospaced ? .mono : design == .serif ? .serif : .sans }
            switch attributes[.font] {
            case let it as UIFont:
                font = TepPDFFont(family: family(it.design), isBold: it.fontWeight.rawValue > 0.25, isItalic: it.isItalic)
                size = it.pointSize
            case let it as NSFont:
                let name = it.fontName.lowercased()
                font = TepPDFFont(
                    family: family(it.design), isBold: it.fontWeight.rawValue > 0.25, isItalic: name.contains("italic") || name.contains("oblique")
                )
                size = it.pointSize
            default: break
            }
            self.color = color(.foregroundColor) ?? self.color
            background = color(.backgroundColor)
            (spacing, rise) = (number(.kern), number(.baselineOffset))
            (isUnderlined, isStruck) = (number(.underlineStyle) != 0, number(.strikethroughStyle) != 0)
            paragraph = attributes[.paragraphStyle] as? NSParagraphStyle ?? paragraph
        }
    }

    private struct Item {
        var glyph: TepPDFFont.Glyph
        var style: Int
        var isSpace: Bool
        var width: CGFloat
    }

    struct Piece {
        var glyphs: [TepPDFFont.Glyph]
        var style: Style
        var x: CGFloat
        var width: CGFloat
    }

    struct Line {
        var pieces: [Piece]
        var top: CGFloat
        var height: CGFloat
        /// Below the top.
        var baseline: CGFloat
    }

    private(set) var lines: [Line] = []
    private(set) var size = CGSize.zero
    private var styles: [Style] = []

    init(_ string: NSAttributedString, width room: CGFloat) {
        guard string.length > 0 else { return }
        var paragraph: [Item] = []
        string.enumerateAttributes(in: NSRange(location: 0, length: string.length)) { attributes, range, _ in
            let style = Style(attributes)
            styles.append(style)
            for character in string.attributedSubstring(from: range).string {
                if character.isNewline {
                    add(paragraph, room, endsWith: style)
                    paragraph = []
                    continue
                }
                for glyph in Self.glyphs(character, style.font) {
                    paragraph.append(Item(
                        glyph: glyph, style: styles.count - 1, isSpace: character.isWhitespace && character != "\u{A0}",
                        width: CGFloat(glyph.width) * style.size / 1000 + style.spacing
                    ))
                }
            }
        }
        add(paragraph, room, endsWith: styles[styles.count - 1])
    }

    /// Something for every character: without its accents if the fonts lack them, or else a question mark.
    private static func glyphs(_ character: Character, _ font: TepPDFFont) -> [TepPDFFont.Glyph] {
        if let glyph = font.glyph(character) { return [glyph] }
        if character == "\t" { return Array(repeating: font.glyph(" ")!, count: 4) }
        TepDiagnostics.report("The text of a PDF is in the fonts that every reader has: for Western European languages, Greek and mathematics. Other characters show without accents or as \"?\".")
        let plain = String(character).folding(options: .diacriticInsensitive, locale: nil).compactMap { font.glyph($0) }
        return plain.isEmpty ? [font.glyph("?")!] : plain
    }

    private mutating func add(_ items: [Item], _ room: CGFloat, endsWith last: Style) {
        let paragraph = items.first.map { styles[$0.style].paragraph } ?? last.paragraph
        let right = paragraph.tailIndent > 0 ? min(paragraph.tailIndent, room) : room + paragraph.tailIndent
        if !lines.isEmpty { size.height += paragraph.paragraphSpacingBefore }
        var rest = items[...], indent = paragraph.firstLineHeadIndent
        repeat {
            let line = rest.prefix(Self.length(rest, right - indent, paragraph.lineBreakMode))
            rest = rest.dropFirst(line.count)
            add(line, from: indent, to: right, paragraph, endsWith: last)
            indent = paragraph.headIndent
        } while !rest.isEmpty
        size.height += paragraph.paragraphSpacing
    }

    /// How many of the items go on one line.
    private static func length(_ items: ArraySlice<Item>, _ room: CGFloat, _ mode: NSLineBreakMode) -> Int {
        guard mode == .byWordWrapping || mode == .byCharWrapping else { return items.count }
        var width: CGFloat = 0, afterSpace = 0
        for (count, item) in items.enumerated() {
            width += item.width
            if item.isSpace {
                // Spaces at the end may stick out.
                afterSpace = count + 1
            } else if width > room + 0.001 {
                return mode == .byWordWrapping && afterSpace > 0 ? afterSpace : Swift.max(count, 1)
            }
        }
        return items.count
    }

    private mutating func add(_ items: ArraySlice<Item>, from left: CGFloat, to right: CGFloat, _ paragraph: NSParagraphStyle, endsWith last: Style) {
        let largest = items.map { styles[$0.style].size }.max() ?? last.size
        var height = largest * (ascent + descent) * (paragraph.lineHeightMultiple > 0 ? paragraph.lineHeightMultiple : 1)
        height = Swift.max(height, paragraph.minimumLineHeight)
        if paragraph.maximumLineHeight > 0 { height = min(height, paragraph.maximumLineHeight) }

        let visible = items.prefix((items.lastIndex { !$0.isSpace } ?? items.startIndex - 1) - items.startIndex + 1)
        let width = visible.reduce(0) { $0 + $1.width }
        let free = right.isFinite && right < .greatestFiniteMagnitude / 2 ? Swift.max(right - left - width, 0) : 0
        var x = left + (paragraph.alignment == .right ? free : paragraph.alignment == .center ? free / 2 : 0)
        size.width = Swift.max(size.width, left + width)

        var pieces: [Piece] = [], rest = visible
        while let first = rest.first {
            let run = rest.prefix { $0.style == first.style }
            let length = run.reduce(0) { $0 + $1.width }
            pieces.append(Piece(glyphs: run.map(\.glyph), style: styles[first.style], x: x, width: length))
            x += length
            rest = rest.dropFirst(run.count)
        }
        lines.append(Line(pieces: pieces, top: size.height, height: height, baseline: height - largest * descent))
        size.height += height + paragraph.lineSpacing
    }

    /// The lines that begin within the rectangle.
    func draw(in rect: CGRect) {
        guard let place = DrawingPlace.all.last else { return }
        let context = place.context
        guard context.isPDF else { return TepDiagnostics.report("Text drawn into a picture doesn't show. It does in a PDF.") }
        func y(_ down: CGFloat) -> CGFloat { place.isFlipped ? rect.minY + down : rect.maxY - down }
        func bar(_ piece: Piece, _ color: CGColor, from top: CGFloat, height: CGFloat) {
            context.setFillColor(color)
            context.fill(CGRect(x: rect.minX + piece.x, y: min(y(top), y(top + height)), width: piece.width, height: height))
        }
        context.saveGState()
        for line in lines where line.top < rect.height {
            for piece in line.pieces {
                let style = piece.style, baseline = line.top + line.baseline - style.rise
                if let background = style.background { bar(piece, background, from: line.top, height: line.height) }
                context.setFillColor(style.color)
                context.draw(
                    piece.glyphs, font: style.font, size: style.size, spacing: style.spacing,
                    at: CGPoint(x: rect.minX + piece.x, y: y(baseline)), isFlipped: place.isFlipped
                )
                if style.isUnderlined { bar(piece, style.color, from: baseline + style.size * 0.08, height: style.size * 0.05) }
                if style.isStruck { bar(piece, style.color, from: baseline - style.size * 0.28, height: style.size * 0.05) }
            }
        }
        context.restoreGState()
    }
}

public extension NSAttributedString {
    func size() -> CGSize { TextLines(self, width: .greatestFiniteMagnitude).size }

    func boundingRect(with size: CGSize, options: NSStringDrawingOptions = [], context: NSStringDrawingContext? = nil) -> CGRect {
        let wraps = options.contains(.usesLineFragmentOrigin) && size.width > 0
        return CGRect(origin: .zero, size: TextLines(self, width: wraps ? size.width : .greatestFiniteMagnitude).size)
    }

    func draw(in rect: CGRect) { TextLines(self, width: rect.width).draw(in: rect) }

    func draw(at point: CGPoint) {
        let lines = TextLines(self, width: .greatestFiniteMagnitude)
        lines.draw(in: CGRect(origin: point, size: lines.size))
    }

    func draw(with rect: CGRect, options: NSStringDrawingOptions = [], context: NSStringDrawingContext? = nil) {
        draw(in: CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: rect.height > 0 ? rect.height : .greatestFiniteMagnitude))
    }
}

public extension String {
    private func with(_ attributes: [NSAttributedString.Key: Any]?) -> NSAttributedString { NSAttributedString(string: self, attributes: attributes) }

    func size(withAttributes attributes: [NSAttributedString.Key: Any]? = nil) -> CGSize { with(attributes).size() }

    func boundingRect(
        with size: CGSize, options: NSStringDrawingOptions = [], attributes: [NSAttributedString.Key: Any]? = nil, context: NSStringDrawingContext?
    ) -> CGRect { with(attributes).boundingRect(with: size, options: options, context: context) }

    func draw(in rect: CGRect, withAttributes attributes: [NSAttributedString.Key: Any]? = nil) { with(attributes).draw(in: rect) }
    func draw(at point: CGPoint, withAttributes attributes: [NSAttributedString.Key: Any]? = nil) { with(attributes).draw(at: point) }

    func draw(
        with rect: CGRect, options: NSStringDrawingOptions = [], attributes: [NSAttributedString.Key: Any]? = nil, context: NSStringDrawingContext?
    ) { with(attributes).draw(with: rect, options: options, context: context) }
}

public extension NSString {
    private var text: String { String(describing: self) }

    func size(withAttributes attributes: [NSAttributedString.Key: Any]? = nil) -> CGSize { text.size(withAttributes: attributes) }

    func boundingRect(
        with size: CGSize, options: NSStringDrawingOptions = [], attributes: [NSAttributedString.Key: Any]? = nil, context: NSStringDrawingContext?
    ) -> CGRect { text.boundingRect(with: size, options: options, attributes: attributes, context: context) }

    func draw(in rect: CGRect, withAttributes attributes: [NSAttributedString.Key: Any]? = nil) { text.draw(in: rect, withAttributes: attributes) }
    func draw(at point: CGPoint, withAttributes attributes: [NSAttributedString.Key: Any]? = nil) { text.draw(at: point, withAttributes: attributes) }

    func draw(
        with rect: CGRect, options: NSStringDrawingOptions = [], attributes: [NSAttributedString.Key: Any]? = nil, context: NSStringDrawingContext?
    ) { text.draw(with: rect, options: options, attributes: attributes, context: context) }
}
#endif
