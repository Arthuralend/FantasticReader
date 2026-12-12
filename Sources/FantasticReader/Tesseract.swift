import AppKit
import ImageIO
import UniformTypeIdentifiers

/// Распознавание через Tesseract (open source, на устройстве).
/// Нужен установленный tesseract: `brew install tesseract`. Языковые модели программа скачивает сама.
enum Tesseract {
    static let candidates = ["/opt/homebrew/bin/tesseract", "/usr/local/bin/tesseract", "/opt/local/bin/tesseract", "/usr/bin/tesseract"]
    static var binary: String? { candidates.first { FileManager.default.isExecutableFile(atPath: $0) } }

    /// ~/Library/Application Support/FantasticReader/tessdata
    static var dataDir: URL {
        let d = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("FantasticReader/tessdata", isDirectory: true)
        try? FileManager.default.createDirectory(at: d, withIntermediateDirectories: true)
        return d
    }

    static func installed() -> Set<String> {
        let files = (try? FileManager.default.contentsOfDirectory(atPath: dataDir.path)) ?? []
        return Set(files.filter { $0.hasSuffix(".traineddata") }.map { String($0.dropLast(".traineddata".count)) })
    }

    static func download(_ code: String, best: Bool) async throws {
        let url: URL
        if let extra = extraModels.first(where: { $0.code == code }) {
            url = try await huggingFaceModelURL(repo: extra.repo)
        } else {
            let repo = best ? "tessdata_best" : "tessdata_fast"
            url = URL(string: "https://github.com/tesseract-ocr/\(repo)/raw/main/\(code).traineddata")!
        }
        let (tmp, resp) = try await URLSession.shared.download(from: url)
        guard (resp as? HTTPURLResponse)?.statusCode == 200 else {
            throw OCRError("Couldn't download language \(code)")
        }
        let dest = dataDir.appendingPathComponent("\(code).traineddata")
        try? FileManager.default.removeItem(at: dest)
        try FileManager.default.moveItem(at: tmp, to: dest)
    }

    /// Находит файл .traineddata в репозитории Hugging Face через его API.
    private static func huggingFaceModelURL(repo: String) async throws -> URL {
        let api = URL(string: "https://huggingface.co/api/models/\(repo)")!
        let (data, resp) = try await URLSession.shared.data(from: api)
        guard (resp as? HTTPURLResponse)?.statusCode == 200,
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw OCRError("Hugging Face is unavailable. Download the file manually from huggingface.co/\(repo) and click “Add .traineddata File…”")
        }
        let files = (json["siblings"] as? [[String: Any]] ?? []).compactMap { $0["rfilename"] as? String }
            .filter { $0.hasSuffix(".traineddata") }
        guard let file = files.first(where: { $0.lowercased().contains("calfa") }) ?? files.first else {
            throw OCRError("No .traineddata file found in huggingface.co/\(repo). Download it manually and click “Add .traineddata File…”")
        }
        let path = file.split(separator: "/").map { String($0).addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? String($0) }
            .joined(separator: "/")
        return URL(string: "https://huggingface.co/\(repo)/resolve/main/\(path)")!
    }

    /// Добавить свой файл модели (.traineddata). Имя файла станет кодом языка.
    @discardableResult
    static func importModel(from src: URL) throws -> String {
        let raw = src.deletingPathExtension().lastPathComponent
        let code = String(raw.map { $0.isLetter || $0.isNumber ? $0 : "_" })
        guard !code.isEmpty else { throw OCRError("Invalid file name") }
        let dest = dataDir.appendingPathComponent("\(code).traineddata")
        try? FileManager.default.removeItem(at: dest)
        try FileManager.default.copyItem(at: src, to: dest)
        return code
    }

    static func delete(_ code: String) {
        try? FileManager.default.removeItem(at: dataDir.appendingPathComponent("\(code).traineddata"))
    }

    static func recognize(cgImage cg: CGImage, languages: [String]) async throws -> (text: String, lines: [OCRLine]) {
        guard let bin = binary else {
            throw OCRError("Tesseract is not installed. In Terminal: brew install tesseract")
        }
        let langs = languages.filter { installed().contains($0) }
        guard !langs.isEmpty else {
            throw OCRError("No Tesseract languages selected: Settings → Tesseract Languages")
        }
        let dir = dataDir
        return try await Task.detached(priority: .userInitiated) {
            let base = FileManager.default.temporaryDirectory.appendingPathComponent("fr-\(UUID().uuidString)")
            let png = base.appendingPathExtension("png")
            let tsv = base.appendingPathExtension("tsv")
            defer { try? FileManager.default.removeItem(at: png); try? FileManager.default.removeItem(at: tsv) }

            guard let dest = CGImageDestinationCreateWithURL(png as CFURL, UTType.png.identifier as CFString, 1, nil) else {
                throw OCRError("Couldn't prepare the image")
            }
            CGImageDestinationAddImage(dest, cg, nil)
            CGImageDestinationFinalize(dest)

            let p = Process()
            p.executableURL = URL(fileURLWithPath: bin)
            p.arguments = [png.path, base.path, "--tessdata-dir", dir.path, "-l", langs.joined(separator: "+"),
                           "--psm", "3", "-c", "tessedit_create_txt=0", "-c", "tessedit_create_tsv=1"]
            p.arguments! += ["--dpi", "300"]
            let err = Pipe()
            p.standardError = err
            p.standardOutput = FileHandle.nullDevice
            try p.run()
            let errData = err.fileHandleForReading.readDataToEndOfFile()
            p.waitUntilExit()
            guard p.terminationStatus == 0, let out = try? String(contentsOf: tsv, encoding: .utf8) else {
                let msg = String(decoding: errData, as: UTF8.self).trimmingCharacters(in: .whitespacesAndNewlines)
                throw OCRError(message: "Tesseract: " + String(msg.suffix(300)))
            }
            return AppleOCR.layout(lines: parseTSV(out, width: CGFloat(cg.width), height: CGFloat(cg.height)))
        }.value
    }

    /// Фото с применённым поворотом из EXIF (Tesseract его не учитывает) или страница PDF.
    static func orientedImage(url: URL, pageIndex: Int?) throws -> CGImage {
        if pageIndex != nil { return try AppleOCR.image(url: url, pageIndex: pageIndex).0 }
        let opts: [CFString: Any] = [kCGImageSourceCreateThumbnailFromImageAlways: true,
                                     kCGImageSourceCreateThumbnailWithTransform: true,
                                     kCGImageSourceThumbnailMaxPixelSize: 10000]
        guard let src = CGImageSourceCreateWithURL(url as CFURL, nil),
              let cg = CGImageSourceCreateThumbnailAtIndex(src, 0, opts as CFDictionary) else {
            throw OCRError("Couldn't open the image")
        }
        return cg
    }

    /// TSV Tesseract: слова (level 5) собираются в строки (block, par, line).
    private static func parseTSV(_ tsv: String, width w: CGFloat, height h: CGFloat) -> [AppleOCR.Line] {
        var order: [String] = []
        var words: [String: [(String, CGRect)]] = [:]
        for row in tsv.components(separatedBy: .newlines).dropFirst() {
            let c = row.components(separatedBy: "\t")
            guard c.count >= 12, c[0] == "5",
                  let l = Double(c[6]), let t = Double(c[7]), let ww = Double(c[8]), let hh = Double(c[9]) else { continue }
            let text = c[11...].joined(separator: "\t").trimmingCharacters(in: .whitespaces)
            guard !text.isEmpty else { continue }
            let key = "\(c[2])-\(c[3])-\(c[4])"
            if words[key] == nil { order.append(key) }
            words[key, default: []].append((text, CGRect(x: l, y: t, width: ww, height: hh)))
        }
        return order.compactMap { key in
            guard let ws = words[key], !ws.isEmpty else { return nil }
            let box = ws.map(\.1).reduce(ws[0].1) { $0.union($1) }
            return AppleOCR.Line(text: ws.map(\.0).joined(separator: " "),
                                 minX: box.minX / w, maxX: box.maxX / w,
                                 midY: 1 - box.midY / h, h: box.height / h)
        }
    }

    // MARK: Список языков tessdata
    struct Language: Identifiable { let code: String; let name: String; var id: String { code } }

    /// Дополнительные модели из других источников.
    struct ExtraModel { let code: String; let name: String; let repo: String }
    static let extraModels = [
        ExtraModel(code: "hye_calfa", name: String(localized: "Armenian — Calfa (20th-century print, old and damaged fonts)"),
                   repo: "calfa-ai/hye-tesseract")
    ]

    /// Все языки: дополнительные модели, стандартные и добавленные вручную.
    static func allLanguages(installed: Set<String>) -> [Language] {
        let base = extraModels.map { Language(code: $0.code, name: $0.name) } + languages
        let known = Set(base.map(\.code))
        let custom = installed.subtracting(known).sorted().map { Language(code: $0, name: String(localized: "Custom file: \($0)")) }
        return base + custom
    }

    /// Коды tessdata и соответствующие ISO-коды для системных названий языков.
    private static let iso: [String: String] = [
        "afr":"af","amh":"am","ara":"ar","asm":"as","aze":"az","bel":"be","ben":"bn","bod":"bo","bos":"bs",
        "bre":"br","bul":"bg","cat":"ca","ceb":"ceb","ces":"cs","chr":"chr","cos":"co","cym":"cy","dan":"da",
        "deu":"de","div":"dv","dzo":"dz","ell":"el","eng":"en","enm":"enm","epo":"eo","est":"et","eus":"eu",
        "fao":"fo","fas":"fa","fil":"fil","fin":"fi","fra":"fr","frk":"de","frm":"frm","fry":"fy","gla":"gd",
        "gle":"ga","glg":"gl","grc":"grc","guj":"gu","hat":"ht","heb":"he","hin":"hi","hrv":"hr","hun":"hu",
        "hye":"hy","iku":"iu","ind":"id","isl":"is","ita":"it","jav":"jv","jpn":"ja","kan":"kn","kat":"ka",
        "kaz":"kk","khm":"km","kir":"ky","kmr":"ku","kor":"ko","lao":"lo","lat":"la","lav":"lv","lit":"lt",
        "ltz":"lb","mal":"ml","mar":"mr","mkd":"mk","mlt":"mt","mon":"mn","mri":"mi","msa":"ms","mya":"my",
        "nep":"ne","nld":"nl","nor":"no","oci":"oc","ori":"or","pan":"pa","pol":"pl","por":"pt","pus":"ps",
        "que":"qu","ron":"ro","rus":"ru","san":"sa","sin":"si","slk":"sk","slv":"sl","snd":"sd","spa":"es",
        "sqi":"sq","srp":"sr","sun":"su","swa":"sw","swe":"sv","syr":"syr","tam":"ta","tat":"tt","tel":"te",
        "tgk":"tg","tha":"th","tir":"ti","ton":"to","tur":"tr","uig":"ug","ukr":"uk","urd":"ur","uzb":"uz",
        "vie":"vi","yid":"yi","yor":"yo"
    ]

    private static let codes = [
        "afr","amh","ara","asm","aze","aze_cyrl","bel","ben","bod","bos","bre","bul","cat","ceb","ces",
        "chi_sim","chi_sim_vert","chi_tra","chi_tra_vert","chr","cos","cym","dan","deu","div","dzo","ell","eng",
        "enm","epo","est","eus","fao","fas","fil","fin","fra","frk","frm","fry","gla","gle","glg","grc","guj",
        "hat","heb","hin","hrv","hun","hye","iku","ind","isl","ita","ita_old","jav","jpn","jpn_vert","kan","kat",
        "kat_old","kaz","khm","kir","kmr","kor","lao","lat","lav","lit","ltz","mal","mar","mkd","mlt","mon","mri",
        "msa","mya","nep","nld","nor","oci","ori","pan","pol","por","pus","que","ron","rus","san","sin","slk",
        "slv","snd","spa","spa_old","sqi","srp","srp_latn","sun","swa","swe","syr","tam","tat","tel","tgk","tha",
        "tir","ton","tur","uig","ukr","urd","uzb","uzb_cyrl","vie","yid","yor"
    ]

    static var languages: [Language] { codes.map { Language(code: $0, name: displayName($0)) } }

    /// Название языка на языке интерфейса macOS (напр. "rus" → "Russian" / "Русский").
    static func displayName(_ code: String) -> String {
        let loc = Locale.current
        var parts = code.split(separator: "_").map(String.init)
        let base = parts.removeFirst()
        var name: String
        if base == "chi", let v = parts.first {
            name = loc.localizedString(forIdentifier: v == "sim" ? "zh_Hans" : "zh_Hant") ?? code
            parts.removeFirst()
        } else {
            name = loc.localizedString(forLanguageCode: iso[base] ?? base) ?? code
        }
        if base == "frk" { name += " (" + (loc.localizedString(forScriptCode: "Latf") ?? "Fraktur") + ")" }
        for p in parts {
            switch p {
            case "vert": name += " (" + String(localized: "vertical") + ")"
            case "old": name += " (" + String(localized: "historic") + ")"
            case "cyrl": name += " (" + (loc.localizedString(forScriptCode: "Cyrl") ?? "Cyrillic") + ")"
            case "latn": name += " (" + (loc.localizedString(forScriptCode: "Latn") ?? "Latin") + ")"
            default: break
            }
        }
        return name.prefix(1).capitalized(with: loc) + name.dropFirst()
    }
}
