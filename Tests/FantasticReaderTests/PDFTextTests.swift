import XCTest
import PDFKit
import CoreText
@testable import FantasticReader

/// PDF с настоящим текстовым слоем → фрагменты → Markdown (таблица и абзац), без OCR.
final class PDFTextTests: XCTestCase {
    private func makePDF() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("fr-test-\(UUID().uuidString).pdf")
        var box = CGRect(x: 0, y: 0, width: 612, height: 792)
        let ctx = try XCTUnwrap(CGContext(url as CFURL, mediaBox: &box, nil))
        ctx.beginPDFPage(nil)
        let font = CTFontCreateWithName("Helvetica" as CFString, 12, nil)
        func draw(_ s: String, _ x: CGFloat, _ y: CGFloat) {
            let line = CTLineCreateWithAttributedString(NSAttributedString(string: s, attributes: [.font: font]))
            ctx.textPosition = CGPoint(x: x, y: y)
            CTLineDraw(line, ctx)
        }
        draw("Quarterly report for the warehouse and the shop, prepared in March.", 72, 720)
        let rows = [["Item", "Qty", "Price"], ["Paper", "2", "10.00"], ["Ink", "1", "25.50"], ["Pens", "12", "6.00"]]
        for (r, row) in rows.enumerated() {
            let y = 660 - CGFloat(r) * 22
            draw(row[0], 72, y); draw(row[1], 280, y); draw(row[2], 420, y)
        }
        ctx.endPDFPage()
        ctx.closePDF()
        return url
    }

    func testTextPDFBecomesMarkdownWithTable() throws {
        let url = try makePDF()
        defer { try? FileManager.default.removeItem(at: url) }
        let page = try XCTUnwrap(PDFDocument(url: url)?.page(at: 0))
        let frags = try XCTUnwrap(AppleOCR.pdfTextLines(page: page))
        let text = AppleOCR.layout(lines: frags.map {
            AppleOCR.Line(text: $0.text, minX: $0.rect.minX, maxX: $0.rect.maxX, midY: $0.rect.midY, h: $0.rect.height)
        }).text
        XCTAssertTrue(text.contains("prepared in March.\n") || text.hasSuffix("prepared in March.") || text.contains("prepared in March.\n\n"), text)
        let dbg = ("TEXT=" + text + " STRING=" + (page.string ?? "nil") + " FRAGS=" +
                   frags.map { "\($0.text) \($0.rect)" }.joined(separator: " ; ")).replacingOccurrences(of: "\n", with: " ‖ ")
        XCTAssertTrue(text.contains("| Item | Qty | Price |"), dbg)
        XCTAssertTrue(text.contains("| Ink | 1 | 25.50 |"), text)
    }
}
