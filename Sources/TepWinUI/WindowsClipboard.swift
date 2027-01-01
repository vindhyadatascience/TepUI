#if os(Windows)
import Foundation
import TepCore
import WinSDK

/// What is on the system's clipboard, whichever program copied it.
enum WindowsClipboard {
    static func text() -> String? {
        contents(of: UINT(CF_UNICODETEXT)) { bytes in
            String(decoding: bytes.bindMemory(to: UInt16.self).prefix { $0 != 0 }, as: UTF16.self)
        }
    }

    /// The format that programs share whole PNG files in, which unlike a bitmap have transparency.
    private static let png = "PNG".withCString(encodedAs: UTF16.self) { RegisterClipboardFormatW($0) }

    /// The one for whole GIF files, which have animations. Programs that draw a GIF of something else also offer a PNG.
    private static let gif = "GIF".withCString(encodedAs: UTF16.self) { RegisterClipboardFormatW($0) }

    private static let htmlFormat = "HTML Format".withCString(encodedAs: UTF16.self) { RegisterClipboardFormatW($0) }

    /// Tells without reading it. Windows makes a CF_DIB of the other kinds of bitmap.
    static var hasImage: Bool { [png, gif, UINT(CF_DIB)].contains { IsClipboardFormatAvailable($0) } }

    /// The contents of a PNG file, or of a GIF file if that is all there is.
    static func image() -> Data? {
        contents(of: png) { pngFile(at: $0) } ?? contents(of: gif) { gifFile(at: $0) } ?? contents(of: UINT(CF_DIB)) { pngFile(ofBitmap: $0) }
    }

    /// What was copied of a page, without the page around it.
    static func html() -> String? { contents(of: htmlFormat) { fragment(ofHTML: $0) } }

    /// The files that were copied in the Explorer.
    static func files() -> [URL] { contents(of: UINT(CF_HDROP)) { paths(inDrop: $0) }?.map { URL(fileURLWithPath: $0) } ?? [] }

    private static func contents<Result>(of format: UINT, _ read: (UnsafeRawBufferPointer) -> Result?) -> Result? {
        guard IsClipboardFormatAvailable(format) else { return nil }
        // Another program may have it open for a moment.
        var attempts = 0
        while !OpenClipboard(nil) {
            attempts += 1
            if attempts == 10 { return nil }
            Sleep(10)
        }
        defer { CloseClipboard() }
        guard let memory = GetClipboardData(format), let start = GlobalLock(memory) else { return nil }
        defer { GlobalUnlock(memory) }
        return read(UnsafeRawBufferPointer(start: start, count: Int(GlobalSize(memory))))
    }

    /// The file without what comes after its end: the memory that it was put in may be longer.
    static func pngFile(at bytes: UnsafeRawBufferPointer) -> Data? {
        guard bytes.starts(with: [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]) else { return nil }
        var chunk = 8
        while chunk + 12 <= bytes.count {
            let length = Int(UInt32(bigEndian: bytes.loadUnaligned(fromByteOffset: chunk, as: UInt32.self)))
            let isLast = bytes[(chunk + 4)..<(chunk + 8)].elementsEqual("IEND".utf8)
            chunk += 12 + length
            if isLast { return chunk <= bytes.count ? Data(bytes[..<chunk]) : nil }
        }
        return nil
    }

    /// The file without the zeros after its last byte, which ends each GIF file.
    static func gifFile(at bytes: UnsafeRawBufferPointer) -> Data? {
        guard bytes.starts(with: "GIF8".utf8), let end = bytes.lastIndex(where: { $0 != 0 }), bytes[end] == 0x3B else { return nil }
        return Data(bytes[...end])
    }

    /// The copied part of "HTML Format": UTF-8 after a header, whose lines tell at which bytes the part starts and ends.
    static func fragment(ofHTML bytes: UnsafeRawBufferPointer) -> String? {
        func offset(_ name: String) -> Int? {
            // The header is short, and the same words may come in the page.
            let line = String(decoding: bytes.prefix(500), as: UTF8.self).split(whereSeparator: \.isNewline).first { $0.hasPrefix(name + ":") }
            return line.flatMap { Int($0.dropFirst(name.count + 1)) }
        }
        guard let start = offset("StartFragment"), let end = offset("EndFragment"), 0 <= start, start <= end, end <= bytes.count else { return nil }
        return String(decoding: bytes[start..<end], as: UTF8.self)
    }

    /// The paths in a `DROPFILES`: a header that tells where they start, and each with a zero after it.
    static func paths(inDrop bytes: UnsafeRawBufferPointer) -> [String]? {
        guard bytes.count >= MemoryLayout<DROPFILES>.size else { return nil }
        let header = bytes.loadUnaligned(as: DROPFILES.self)
        let start = Int(header.pFiles)
        guard header.fWide.boolValue, start >= MemoryLayout<DROPFILES>.size, start <= bytes.count else { return nil }
        let units = stride(from: start, to: bytes.count - 1, by: 2).map { bytes.loadUnaligned(fromByteOffset: $0, as: UInt16.self) }
        return units.split(separator: 0, omittingEmptySubsequences: false).prefix { !$0.isEmpty }.map { String(decoding: $0, as: UTF16.self) }
    }

    /// A PNG file of a "packed DIB": a header, perhaps masks and a palette, and the pixels. Another program made it,
    /// so nothing in it can be relied on.
    static func pngFile(ofBitmap bytes: UnsafeRawBufferPointer) -> Data? {
        let shortest = MemoryLayout<BITMAPINFOHEADER>.size
        guard bytes.count >= shortest else { return nil }
        let header = bytes.loadUnaligned(as: BITMAPINFOHEADER.self)
        let (width, height, bits) = (Int(header.biWidth), abs(Int(header.biHeight)), Int(header.biBitCount))
        let hasMasks = Int(header.biCompression) == Int(BI_BITFIELDS)
        guard Int(header.biSize) >= shortest, hasMasks || Int(header.biCompression) == Int(BI_RGB), [1, 4, 8, 16, 24, 32].contains(bits),
              width > 0, height > 0, width <= 32_768, height <= 32_768, width * height <= 100_000_000 else { return nil }
        let colors = header.biClrUsed > 0 ? Int(header.biClrUsed) : bits <= 8 ? 1 << bits : 0
        let start = Int(header.biSize) + (hasMasks && Int(header.biSize) == shortest ? 12 : 0) + colors * 4
        guard start + (width * bits + 31) / 32 * 4 * height <= bytes.count else { return nil }

        // Windows turns any kind into rows of blue, green, red and an unused byte, from the top.
        var plain = BITMAPINFO()
        plain.bmiHeader.biSize = DWORD(shortest)
        plain.bmiHeader.biWidth = LONG(width)
        plain.bmiHeader.biHeight = LONG(-height)
        plain.bmiHeader.biPlanes = 1
        plain.bmiHeader.biBitCount = 32
        var pixels: UnsafeMutableRawPointer?
        guard let context = CreateCompatibleDC(nil) else { return nil }
        defer { DeleteDC(context) }
        guard let bitmap = CreateDIBSection(context, &plain, UINT(DIB_RGB_COLORS), &pixels, nil, 0), let pixels else { return nil }
        defer { DeleteObject(bitmap) }
        let last = SelectObject(context, bitmap)
        defer { SelectObject(context, last) }
        // The masks and the palette follow the header, which needn't be aligned.
        let info = UnsafeMutableRawBufferPointer.allocate(byteCount: max(start, MemoryLayout<BITMAPINFO>.size), alignment: 16)
        defer { info.deallocate() }
        info.copyBytes(from: bytes[..<start])
        let (w, h) = (Int32(width), Int32(height))
        guard StretchDIBits(context, 0, 0, w, h, 0, 0, w, h, bytes.baseAddress! + start,
                            info.baseAddress!.assumingMemoryBound(to: BITMAPINFO.self), UINT(DIB_RGB_COLORS), DWORD(SRCCOPY)) != 0 else { return nil }
        GdiFlush()
        let from = pixels.assumingMemoryBound(to: UInt8.self)
        let rgba = [UInt8](unsafeUninitializedCapacity: width * height * 4) { to, count in
            for pixel in stride(from: 0, to: width * height * 4, by: 4) {
                (to[pixel], to[pixel + 1], to[pixel + 2], to[pixel + 3]) = (from[pixel + 2], from[pixel + 1], from[pixel], 255)
            }
            count = width * height * 4
        }
        return TepRasterImageEncoder.encodePNG(rgba: Data(rgba), width: width, height: height)
    }
}
#endif
