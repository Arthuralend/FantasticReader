import XCTest
@testable import FantasticReader

final class LayoutTests: XCTestCase {
    private func line(_ t: String, _ x: CGFloat, _ w: CGFloat, _ y: CGFloat, h: CGFloat = 0.02) -> AppleOCR.Line {
        AppleOCR.Line(text: t, minX: x, maxX: x + w, midY: y, h: h)
    }

    func testBorderlessTableBecomesMarkdownTable() {
        var raw: [AppleOCR.Line] = [line("Invoice for March", 0.1, 0.8, 0.95)]
        let data = [["Item", "Qty", "Price"], ["Paper", "2", "10.00"], ["Ink", "1", "25.50"], ["Pens | blue", "12", "6.00"]]
        for (r, row) in data.enumerated() {
            let y = 0.8 - CGFloat(r) * 0.04
            raw.append(line(row[0], 0.1, 0.15, y))
            raw.append(line(row[1], 0.45, 0.05, y))
            raw.append(line(row[2], 0.70, 0.08, y))
        }
        let text = AppleOCR.layout(lines: raw).text
        XCTAssertTrue(text.contains("| Item | Qty | Price |"), text)
        XCTAssertTrue(text.contains("| --- | --- | --- |"), text)
        XCTAssertTrue(text.contains("| Pens \\| blue | 12 | 6.00 |"), text)
        XCTAssertTrue(text.hasPrefix("Invoice for March"), text)
    }

    func testTwoColumnProseIsNotATable() {
        let long = "This is a long line of ordinary prose text in a column"
        var raw: [AppleOCR.Line] = []
        for r in 0..<4 {
            let y = 0.9 - CGFloat(r) * 0.03
            raw.append(line(long, 0.05, 0.4, y))
            raw.append(line(long, 0.55, 0.4, y))
        }
        XCTAssertFalse(AppleOCR.layout(lines: raw).text.contains("|"))
    }

    func testNumberedItemsStartNewParagraphs() {
        let raw = [line("First paragraph of text that runs across the page", 0.1, 0.8, 0.9),
                   line("1. first item that is long enough to fill the line", 0.1, 0.8, 0.87),
                   line("2. second item that is long enough to fill the line", 0.1, 0.8, 0.84)]
        let paras = AppleOCR.layout(lines: raw).text.components(separatedBy: "\n\n")
        XCTAssertEqual(paras.count, 3, paras.description)
    }

    func testMarkdownPage() {
        let md = MarkdownText.page("# Title\n\n> line one\n> line two\n\n• bullet\n\n#hashtag text\n\n| a | b |\n| --- | --- |\n| 1 | 2 |")
        XCTAssertTrue(md.contains("> line one  \n> line two\n"), md)
        XCTAssertTrue(md.contains("- bullet"), md)
        XCTAssertTrue(md.contains("# Title"), md)
        XCTAssertTrue(md.contains("| 1 | 2 |"), md)
        XCTAssertEqual(MarkdownText.document(pages: ["A", "", "B"]), "A\n\n---\n\nB\n")
    }

    func testTablesForDocx() {
        XCTAssertEqual(MarkdownText.plainTables("x\n| a | b \\| c |\n| --- | --- |\n| 1 | 2 |"), "x\na\tb | c\n1\t2")
    }
}
