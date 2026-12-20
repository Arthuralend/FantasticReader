import Foundation

/// Поиск таблиц без рамок по положению фрагментов: строки, где текст разбит на колонки
/// с большими промежутками и колонки выровнены друг под другом
/// (подход из _extract_tables_from_words в microsoft/markitdown).
enum TableDetector {
    struct Table { let end: Int; let markdown: String }

    /// Ключ — номер первой строки таблицы, end — номер строки сразу после неё.
    static func detect(rows: [[AppleOCR.Line]], lineH: CGFloat) -> [Int: Table] {
        let minGap = max(lineH * 1.5, 0.02)
        func tabular(_ r: [AppleOCR.Line]) -> Bool {
            r.count >= 2 && zip(r, r.dropFirst()).allSatisfy { $1.minX - $0.maxX > minGap }
        }
        var result: [Int: Table] = [:]
        var i = 0
        while i < rows.count {
            guard tabular(rows[i]) else { i += 1; continue }
            var j = i
            while j < rows.count, tabular(rows[j]) { j += 1 }
            if j - i >= 3, let md = markdown(Array(rows[i..<j])) { result[i] = Table(end: j, markdown: md) }
            i = j
        }
        return result
    }

    private static func markdown(_ rows: [[AppleOCR.Line]]) -> String? {
        // Начала колонок: кластеры левых краёв фрагментов
        var starts: [[CGFloat]] = []
        for x in rows.flatMap({ $0.map(\.minX) }).sorted() {
            if let last = starts.last?.last, x - last <= 0.03 { starts[starts.count - 1].append(x) } else { starts.append([x]) }
        }
        let cols = starts.map { $0.reduce(0, +) / CGFloat($0.count) }
        let maxSegs = rows.map(\.count).max() ?? 0
        guard (2...10).contains(cols.count), cols.count <= maxSegs + 1 else { return nil }

        let table: [[String]] = rows.map { r in
            var cells = Array(repeating: "", count: cols.count)
            for seg in r {
                let c = cols.indices.min { abs(cols[$0] - seg.minX) < abs(cols[$1] - seg.minX) }!
                cells[c] = cells[c].isEmpty ? seg.text : cells[c] + " " + seg.text
            }
            return cells
        }
        // Таблица — это короткие значения, а не абзацы текста (две колонки текста — не таблица)
        let filled = table.flatMap { $0 }.filter { !$0.isEmpty }
        guard !filled.isEmpty, Double(filled.filter { $0.count > 30 }.count) / Double(filled.count) <= 0.3 else { return nil }

        func row(_ cells: [String]) -> String {
            "| " + cells.map { $0.replacingOccurrences(of: "|", with: "\\|") }.joined(separator: " | ") + " |"
        }
        var out = [row(table[0]), "|" + Array(repeating: " --- |", count: cols.count).joined()]
        out += table.dropFirst().map(row)
        return out.joined(separator: "\n")
    }
}

/// Разметка распознанного текста ↔ Markdown и простой текст.
enum MarkdownText {
    static func isTableRow(_ line: String) -> Bool { line.hasPrefix("|") && line.hasSuffix("|") && line.count > 1 }
    static func isTableSeparator(_ line: String) -> Bool {
        isTableRow(line) && line.allSatisfy { "|-: ".contains($0) }
    }
    static func cells(_ line: String) -> [String] {
        var s = line.trimmingCharacters(in: .whitespaces)
        s = String(s.dropFirst().dropLast())
        var cells: [String] = [], cur = "", escaped = false
        for ch in s {
            if escaped { cur.append(ch); escaped = false }
            else if ch == "\\" { escaped = true }
            else if ch == "|" { cells.append(cur.trimmingCharacters(in: .whitespaces)); cur = "" }
            else { cur.append(ch) }
        }
        cells.append(cur.trimmingCharacters(in: .whitespaces))
        return cells
    }

    /// Документ Markdown из страниц: списки с маркерами "•" → "- ", строки стихов с переносом,
    /// страницы разделены линией.
    static func document(pages: [String]) -> String {
        pages.map(page).filter { !$0.isEmpty }.joined(separator: "\n\n---\n\n") + "\n"
    }

    static func page(_ text: String) -> String {
        var out: [String] = []
        let lines = text.components(separatedBy: .newlines)
        for (i, raw) in lines.enumerated() {
            let line = raw.trimmingCharacters(in: .whitespaces)
            if line.isEmpty { if out.last?.isEmpty == false { out.append("") }; continue }
            if line.hasPrefix("#") || isTableRow(line) { out.append(line); continue }
            if line.hasPrefix(">") {
                // строки одного стихотворения — жёсткий перенос, иначе Markdown склеит их
                let nextIsVerse = i + 1 < lines.count && lines[i + 1].trimmingCharacters(in: .whitespaces).hasPrefix(">")
                out.append(nextIsVerse ? line + "  " : line); continue
            }
            if let f = line.first, "•▪◦●■·".contains(f) {
                out.append("- " + line.dropFirst().trimmingCharacters(in: .whitespaces)); continue
            }
            out.append(escape(line))
        }
        while out.last?.isEmpty == true { out.removeLast() }
        return out.joined(separator: "\n")
    }

    /// Обычный абзац не должен случайно стать заголовком, цитатой или таблицей.
    private static func escape(_ line: String) -> String {
        if let f = line.first, "#>|+".contains(f) { return "\\" + line }
        return line
    }

    /// Таблицы для DOCX/PDF: ячейки через табуляцию, строка-разделитель убирается.
    static func plainTables(_ text: String) -> String {
        text.components(separatedBy: .newlines).compactMap { raw -> String? in
            let line = raw.trimmingCharacters(in: .whitespaces)
            if isTableSeparator(line) { return nil }
            return isTableRow(line) ? cells(line).joined(separator: "\t") : raw
        }.joined(separator: "\n")
    }
}
