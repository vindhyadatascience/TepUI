import Foundation
@testable import TepCore
import TepCoreGraphics
import Testing
#if canImport(PDFKit)
import PDFKit
#endif

@Suite("PDF files")
struct PDFTests {
    // On a Mac, Apple has all of these names too.
    private typealias Context = TepCoreGraphics.CGContext
    private typealias Consumer = TepCoreGraphics.CGDataConsumer

    /// The unpacked streams of a file, in their order.
    private func streams(_ data: Data) -> [String] {
        var found: [String] = [], rest = data[...]
        while let start = rest.range(of: Data("\nstream\n".utf8)), let end = rest.range(of: Data("\nendstream".utf8), in: start.upperBound..<rest.endIndex) {
            var inflater = TestInflater([UInt8](rest[start.upperBound..<end.lowerBound]))
            found.append(String(decoding: inflater.inflate(), as: UTF8.self))
            rest = rest[end.upperBound...]
        }
        return found
    }

    private func draw(_ size: CGSize = CGSize(width: 300, height: 200), _ info: [AnyHashable: Any]? = nil, _ actions: (Context) -> Void) throws -> Data {
        let data = NSMutableData()
        var box = CGRect(origin: CGPoint(x: 0, y: 0), size: size)
        let consumer = try #require(Consumer(data: data))
        let made = Context(consumer: consumer, mediaBox: &box, info)
        let context = try #require(made)
        context.beginPDFPage(nil)
        actions(context)
        context.endPDFPage()
        context.closePDF()
        return Data(referencing: data)
    }

    @Test("The table at the end names where each object begins")
    func table() throws {
        let data = try draw(CGSize(width: 300, height: 200), [TepCoreGraphics.kCGPDFContextTitle: "Zoë"]) { $0.fill(CGRect(x: 1, y: 2, width: 3, height: 4)) }
        let table = try #require(data.range(of: Data("xref\n".utf8)))
        let tail = String(decoding: data[table.lowerBound...], as: UTF8.self)
        #expect(tail.contains("startxref\n\(table.lowerBound)\n%%EOF"))
        let starts = tail.split(separator: "\n").filter { $0.hasSuffix(" n ") }.compactMap { Int($0.prefix(10)) }
        #expect(starts.count == 6)
        for (index, start) in starts.enumerated() {
            #expect(String(decoding: data[start...].prefix(7), as: UTF8.self) == "\(index + 1) 0 obj")
        }
        #expect(data.range(of: Data("/Title <FEFF005A006F00EB>".utf8)) != nil || data.range(of: Data("/Title <FEFF005a006f00eb>".utf8)) != nil)
    }

    @Test("Shapes follow the transform of their time, and states come back")
    func shapes() throws {
        let data = try draw { context in
            context.saveGState()
            context.translateBy(x: 10, y: 20)
            context.scaleBy(x: 2, y: 2)
            context.setFillColor(red: 1, green: 0, blue: 0, alpha: 0.5)
            context.fill(CGRect(x: 1, y: 1, width: 5, height: 5))
            context.restoreGState()
            context.rotate(by: .pi / 2)
            context.setLineWidth(3)
            context.move(to: CGPoint(x: 10, y: 0))
            context.addLine(to: CGPoint(x: 20, y: 0))
            context.strokePath()
            context.saveGState() // and never back
            context.clip(to: CGRect(x: 0, y: 0, width: 9, height: 9))
        }
        let page = try #require(streams(data).first)
        #expect(page.contains("1 0 0 rg"))
        #expect(page.contains("12 22 m\n22 22 l\n22 32 l\n12 32 l\nh\nf"))
        #expect(page.contains("Q\n0 0 0 rg"))
        #expect(page.contains("3 w 0 J 0 j [] 0 d\n0 10 m\n0 20 l\nS"))
        #expect(page.hasSuffix("W n\nQ\n"))
        #expect(data.range(of: Data("/ca 0.5 /CA 1".utf8)) != nil)
    }

    #if canImport(PDFKit)
    @Test("Apple's PDFKit reads it")
    func apple() throws {
        let data = try draw { context in
            let font = TepPDFFont(family: .sans, isBold: false, isItalic: false)
            context.draw("Zoë ≥ 5 µm".compactMap { font.glyph($0) }, font: font, size: 12, spacing: 0, at: CGPoint(x: 10, y: 10), isFlipped: false)
            context.beginPDFPage(nil)
        }
        let document = try #require(PDFDocument(data: data))
        #expect(document.pageCount == 2)
        #expect(document.page(at: 0)?.bounds(for: .mediaBox) == CGRect(x: 0, y: 0, width: 300, height: 200))
        #expect(document.string?.contains("Zoë ≥ 5 µm") == true)
    }
    #endif

    #if !canImport(Darwin)
    private let font: [NSAttributedString.Key: Any] = [.font: UIFont.monospacedSystemFont(ofSize: 10)]

    /// Each text with where it stands.
    private func texts(_ page: String) -> [(String, [Double])] {
        page.split(separator: "\n").filter { $0.hasPrefix("BT") }.map { line in
            let words = line.split(separator: " ")
            let hex = Array(words[13].dropFirst().dropLast())
            let codes = stride(from: 0, to: hex.count, by: 2).compactMap { UInt8(String(hex[$0...($0 + 1)]), radix: 16) }
            return (String(decoding: codes, as: UTF8.self), words[6..<12].compactMap { Double($0) })
        }
    }

    @Test("UIKit's pages go down from the top, and their text stands upright")
    func renderer() throws {
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = [kCGPDFContextCreator as String: "Tests"]
        let data = UIGraphicsPDFRenderer(bounds: CGRect(x: 0, y: 0, width: 300, height: 200), format: format).pdfData { page in
            page.beginPage()
            ("Up" as NSString).draw(at: CGPoint(x: 20, y: 30), withAttributes: font)
            page.beginPage()
            UIColor.red.setFill()
            UIBezierPath(rect: CGRect(x: 0, y: 0, width: 10, height: 10)).fill()
        }
        let pages = streams(data)
        #expect(pages.count == 2)
        let text = try #require(texts(pages[0]).first)
        #expect(text.0 == "Up")
        #expect(text.1 == [1, 0, 0, 1, 20, 160.48]) // 200 - 30 - 9.52
        #expect(pages[1].contains("0 200 m\n10 200 l\n10 190 l"))
        #expect(UIGraphicsGetCurrentContext() == nil)
    }

    @Test("Text wraps at spaces, and as many lines show as begin in the rectangle")
    func wrapping() throws {
        let data = NSMutableData()
        UIGraphicsBeginPDFContextToData(data, .zero, nil)
        UIGraphicsBeginPDFPage()
        // Courier's letters are 6 wide at this size.
        let text = "one two three\nabcdefghijklmn"
        let room = text.boundingRect(with: CGSize(width: 50, height: 1000), options: .usesLineFragmentOrigin, attributes: font, context: nil)
        #expect(abs(room.height - 4 * 11.93) < 0.01)
        #expect(room.width == 48)
        text.draw(in: CGRect(x: 0, y: 0, width: 50, height: 30), withAttributes: font)
        UIGraphicsEndPDFContext()
        #expect(texts(try #require(streams(data as Data).first)).map(\.0) == ["one two", "three", "abcdefgh"])
        #expect(UIGraphicsGetCurrentContext() == nil)
    }

    @Test("Attributes: alignment, font, color, underline")
    func attributes() throws {
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = .right
        let text = NSMutableAttributedString(string: "ab", attributes: [.font: UIFont.monospacedSystemFont(ofSize: 10), .paragraphStyle: paragraph])
        text.append(NSAttributedString(string: "cd", attributes: [
            .font: NSFont.boldSystemFont(ofSize: 10), .foregroundColor: UIColor(red: 0, green: 0, blue: 1, alpha: 1),
            .underlineStyle: NSUnderlineStyle.single.rawValue, .paragraphStyle: paragraph,
        ]))
        let data = try draw { context in
            NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
            text.draw(in: CGRect(x: 0, y: 100, width: 100, height: 50))
            NSGraphicsContext.current = nil
        }
        let page = try #require(streams(data).first), found = texts(page)
        #expect(found.map(\.0) == ["ab", "cd"])
        // c and d are 5.56 and 6.11 wide in Helvetica Bold.
        #expect(abs(found[0].1[4] - (100 - 12 - 11.67)) < 0.01)
        #expect(abs(found[1].1[5] - (150 - 9.52)) < 0.01)
        #expect(page.contains("0 0 1 rg"))
        #expect(data.range(of: Data("/BaseFont /Helvetica-Bold".utf8)) != nil)
    }

    @Test("Characters that the fonts lack")
    func characters() throws {
        let messages = TepDiagnostics.collecting {
            _ = NSAttributedString(string: "≥ 5 – “α”", attributes: font).size()
        }
        #expect(messages.isEmpty)
        let data = try draw { context in
            UIGraphicsPushContext(context)
            "Dvořák 猫".draw(at: .zero, withAttributes: font)
            UIGraphicsPopContext()
        }
        #expect(texts(try #require(streams(data).first)).first?.0.hasPrefix("Dvor") == true)
    }
    #endif
}
