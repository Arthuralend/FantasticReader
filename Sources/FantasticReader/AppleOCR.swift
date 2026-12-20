import AppKit
import PDFKit
import Vision
import ImageIO

/// Распознавание на устройстве через Apple Vision: без интернета и без ключа.
/// Подходит для русского, украинского, английского и других языков, которые поддерживает macOS.
enum AppleOCR {
    static let preferredLanguages = ["en-US"]

    static func recognize(cgImage: CGImage) async throws -> (text: String, lines: [OCRLine]) {
        try await Task.detached(priority: .userInitiated) { try recognize(image: cgImage, orientation: .up) }.value
    }

    static func recognize(url: URL, pageIndex: Int?) async throws -> (text: String, lines: [OCRLine]) {
        try await Task.detached(priority: .userInitiated) {
            let (img, orientation) = try image(url: url, pageIndex: pageIndex)
            return try recognize(image: img, orientation: orientation)
        }.value
    }

    // MARK: Изображение страницы (фото с учётом поворота из EXIF, или страница PDF)
    static func image(url: URL, pageIndex: Int?) throws -> (CGImage, CGImagePropertyOrientation) {
        if let idx = pageIndex {
            guard let page = PDFDocument(url: url)?.page(at: idx) else { throw OCRError("Couldn't open the PDF page") }
            let b = page.bounds(for: .mediaBox)
            let img = page.thumbnail(of: CGSize(width: b.width * 3, height: b.height * 3), for: .mediaBox)
            guard let cg = img.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
                throw OCRError("Couldn't render the PDF page")
            }
            return (cg, .up)
        }
        guard let src = CGImageSourceCreateWithURL(url as CFURL, nil),
              let cg = CGImageSourceCreateImageAtIndex(src, 0, nil) else {
            throw OCRError("Couldn't open the image")
        }
        let props = CGImageSourceCopyPropertiesAtIndex(src, 0, nil) as? [CFString: Any]
        let raw = (props?[kCGImagePropertyOrientation] as? UInt32) ?? 1
        return (cg, CGImagePropertyOrientation(rawValue: raw) ?? .up)
    }

    private static func recognize(image: CGImage, orientation: CGImagePropertyOrientation) throws -> (text: String, lines: [OCRLine]) {
        let req = VNRecognizeTextRequest()
        req.recognitionLevel = .accurate
        req.usesLanguageCorrection = true
        if #available(macOS 13.0, *) { req.automaticallyDetectsLanguage = true }
        let supported = (try? req.supportedRecognitionLanguages()) ?? []
        // Языки системы пользователя в приоритете, затем английский
        var langs: [String] = []
        for pref in Locale.preferredLanguages + preferredLanguages {
            let code = String(pref.prefix(2))
            if let m = supported.first(where: { $0 == pref || $0.hasPrefix(code) }), !langs.contains(m) { langs.append(m) }
        }
        if !langs.isEmpty { req.recognitionLanguages = langs }
        try VNImageRequestHandler(cgImage: image, orientation: orientation).perform([req])
        return layout(req.results ?? [])
    }

    // MARK: Сборка строк в абзацы
    /// Строка/фрагмент текста: координаты 0…1, начало снизу слева.
    struct Line { var text: String; var minX, maxX, midY, h: CGFloat }

    private static func median(_ v: [CGFloat]) -> CGFloat {
        let s = v.sorted(); return s.isEmpty ? 0 : s[s.count / 2]
    }

    private static func layout(_ obs: [VNRecognizedTextObservation]) -> (text: String, lines: [OCRLine]) {
        layout(lines: obs.compactMap { o -> Line? in
            guard let t = o.topCandidates(1).first?.string else { return nil }
            let b = o.boundingBox
            return Line(text: t, minX: b.minX, maxX: b.maxX, midY: b.midY, h: b.height)
        })
    }

    /// Общая сборка строк в абзацы (Apple Vision, Tesseract, Google Cloud Vision, текстовый слой PDF).
    /// Возвращает текст с разметкой Markdown ("# " заголовок, "> " стих, "| … |" таблица)
    /// и исходные фрагменты с координатами.
    static func layout(lines raw: [Line]) -> (text: String, lines: [OCRLine]) {
        let items = raw.sorted { $0.midY > $1.midY }
        let boxes = items.map { OCRLine(text: $0.text, rect: CGRect(x: $0.minX, y: $0.midY - $0.h / 2, width: $0.maxX - $0.minX, height: $0.h)) }

        // Фрагменты на одной высоте — одна строка (фрагменты сохраняем: по ним ищутся таблицы)
        var rows: [[Line]] = []
        for it in items {
            if let ref = rows.last?.first, abs(ref.midY - it.midY) < min(ref.h, it.h) * 0.5 {
                rows[rows.count - 1].append(it)
            } else { rows.append([it]) }
        }
        rows = rows.map { $0.sorted { $0.minX < $1.minX } }
        let lines = rows.map { r -> Line in
            Line(text: r.map(\.text).joined(separator: " "), minX: r.map(\.minX).min()!,
                 maxX: r.map(\.maxX).max()!, midY: r[0].midY, h: r[0].h)
        }
        guard !lines.isEmpty else { return ("", []) }

        let left = median(lines.map(\.minX))
        let right = lines.map(\.maxX).sorted()[Int(Double(lines.count - 1) * 0.9)]
        let lineH = median(lines.map(\.h))
        let blockCenter = (left + right) / 2

        var out: [String] = []
        var cur = ""
        var prev: Line?
        var prevVerse = false
        func flush() { if !cur.isEmpty { out.append(cur); cur = "" } }

        let tables = TableDetector.detect(rows: rows, lineH: lineH)
        var skipUntil = 0
        for (idx, l) in lines.enumerated() {
            if idx < skipUntil { continue }
            if let t = tables[idx] {
                flush(); out.append(t.markdown); prev = nil; prevVerse = false; skipUntil = t.end; continue
            }
            let indent = l.minX - left
            let width = l.maxX - l.minX
            let centered = abs((l.minX + l.maxX) / 2 - blockCenter) < 0.04 && width < (right - left) * 0.6 && indent > 0.05

            if centered {
                flush(); out.append("# " + l.text); prev = l; prevVerse = false; continue
            }
            if indent > 0.2 { // строки, сдвинутые далеко вправо: стихи, эпиграфы
                flush()
                if prevVerse, let last = out.last { out[out.count - 1] = last + "\n> " + l.text }
                else { out.append("> " + l.text) }
                prev = l; prevVerse = true; continue
            }
            var newPara = cur.isEmpty
            if let p = prev {
                if p.midY - l.midY > lineH * 2.2 { newPara = true }   // большой интервал
                if p.maxX < right - 0.1 { newPara = true }            // предыдущая строка короткая
                if prevVerse { newPara = true }
            }
            if indent > 0.015 { newPara = true }                      // красная строка
            if let f = l.text.first, "-—–•▪◦●■*·".contains(f) { newPara = true } // реплика диалога, пункт списка
            if l.text.range(of: #"^(\d{1,3}[.)]|[a-zа-я]\))\s"#, options: .regularExpression) != nil { newPara = true } // 1. / 2) / а)

            if newPara { flush(); cur = l.text }
            else if cur.hasSuffix("-"), cur.dropLast().last?.isLetter == true {
                cur = String(cur.dropLast()) + l.text                 // убираем перенос
            } else { cur += " " + l.text }
            prev = l; prevVerse = false
        }
        flush()
        return (out.joined(separator: "\n\n"), boxes)
    }

    /// Текстовый слой PDF (если документ не отсканирован) — фрагменты с координатами без распознавания.
    /// Как в markitdown/pdfplumber: символы собираются в фрагменты по положению, большой промежуток
    /// между символами разделяет фрагменты (колонки таблиц), а сканы идут в OCR.
    static func pdfTextLines(url: URL, pageIndex: Int) -> [OCRLine]? {
        guard let page = PDFDocument(url: url)?.page(at: pageIndex) else { return nil }
        return pdfTextLines(page: page)
    }

    static func pdfTextLines(page: PDFPage) -> [OCRLine]? {
        guard page.rotation % 360 == 0, let text = page.string, text.filter({ $0.isLetter }).count >= 20 else { return nil }
        let box = page.bounds(for: .mediaBox)
        guard box.width > 0, box.height > 0 else { return nil }
        let rtl = text.unicodeScalars.contains { (0x0590...0x08FF).contains($0.value) }
        let raw = rtl ? lineSelections(page: page) : characterFragments(page: page, text: text)
        let lines = raw.map { r -> Line in
            Line(text: r.text, minX: (r.rect.minX - box.minX) / box.width, maxX: (r.rect.maxX - box.minX) / box.width,
                 midY: (r.rect.midY - box.minY) / box.height, h: r.rect.height / box.height)
        }
        let result = layout(lines: lines).lines
        return result.isEmpty ? nil : result
    }

    private static func characterFragments(page: PDFPage, text: String) -> [(text: String, rect: CGRect)] {
        // page.string содержит добавленные переводы строк, поэтому символы берём по индексам самой страницы
        var out: [(text: String, rect: CGRect)] = []
        var cur: (text: String, rect: CGRect)?
        var pendingSpace = false
        var lastRect: CGRect?
        func close() {
            if let c = cur { let t = c.text.trimmingCharacters(in: .whitespaces); if !t.isEmpty { out.append((t, c.rect)) } }
            cur = nil; pendingSpace = false
        }
        for i in 0..<page.numberOfCharacters {
            guard let sel = page.selection(for: NSRange(location: i, length: 1)), let ch = sel.string, !ch.isEmpty else { continue }
            if ch.rangeOfCharacter(from: .newlines) != nil { close(); continue }
            if ch.trimmingCharacters(in: .whitespaces).isEmpty { pendingSpace = true; continue }
            let r = sel.bounds(for: page)   // characterBounds(at:) нумерует символы иначе
            guard r.width > 0, r.height > 0 else { continue }
            // на месте перевода строки PDFKit повторно отдаёт предыдущий символ
            if let p = lastRect, abs(p.minX - r.minX) < 0.01, abs(p.minY - r.minY) < 0.01 { continue }
            lastRect = r
            if let c = cur {
                let h = max(r.height, c.rect.height)
                let gap = r.minX - c.rect.maxX
                if abs(r.midY - c.rect.midY) < h * 0.5, gap < h * 1.2, gap > -h {
                    let space = (pendingSpace || gap > h * 0.25) && !c.text.hasSuffix(" ")
                    cur = (c.text + (space ? " " : "") + ch, c.rect.union(r))
                    pendingSpace = false
                    continue
                }
                close()
            }
            cur = (ch, r); pendingSpace = false
        }
        close()
        return out
    }

    private static func lineSelections(page: PDFPage) -> [(text: String, rect: CGRect)] {
        guard let sel = page.selection(for: page.bounds(for: .mediaBox)) else { return [] }
        return sel.selectionsByLine().compactMap { s in
            guard let t = s.string?.trimmingCharacters(in: .whitespacesAndNewlines), !t.isEmpty else { return nil }
            return (t, s.bounds(for: page))
        }
    }
}
