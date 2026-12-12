import Foundation

struct OCRError: LocalizedError {
    let message: String
    init(message: String) { self.message = message }
    /// Локализуемое сообщение (ключ — английский текст).
    init(_ value: String.LocalizationValue) { self.message = String(localized: value) }
    var errorDescription: String? { message }
}
