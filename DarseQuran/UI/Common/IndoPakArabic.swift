import UIKit

// The website's rehype-indo-pak-arabic.ts: the same letters, sizes and rules.

private let arabicRun = try! NSRegularExpression(pattern: "[\\u0600-\\u06FF]+(?:\\s+[\\u0600-\\u06FF]+)*")
private let paragraphSize: CGFloat = 1.625
private let inlineSize: CGFloat = 1.25

extension NSAttributedString.Key {
    static let indoPakParagraph = NSAttributedString.Key("indoPakParagraph")
}

/// Sets whole Arabic paragraphs, or the Arabic inside a sentence, in Indo-Pak Nastaleeq; Urdu is left alone.
func markIndoPakArabic(_ text: NSMutableAttributedString, size: CGFloat) {
    let string = text.string as NSString
    var start = 0
    while start < string.length {
        let line = string.lineRange(for: NSRange(location: start, length: 0))
        markLine(text, line, string.substring(with: line), size: size)
        start = NSMaxRange(line)
    }
}

private func markLine(_ text: NSMutableAttributedString, _ range: NSRange, _ line: String, size: CGFloat) {
    let runs = arabicRun.matches(in: text.string, range: range).map(\.range)
    guard let first = runs.first, line.range(of: "[ٹڈڑںےۓہھگچپ]", options: .regularExpression) == nil else { return }
    let lineSize = (text.attribute(.font, at: first.location, effectiveRange: nil) as? UIFont)?.pointSize ?? size
    let style = text.attribute(.paragraphStyle, at: range.location, effectiveRange: nil) as? NSParagraphStyle
    let isParagraph = lineSize <= size && (style?.textLists.isEmpty ?? true)
    let hasLatin = line.range(of: "\\p{Script=Latin}", options: .regularExpression) != nil
    if isParagraph, !hasLatin {
        text.addAttributes([.font: indoPakFont(size * paragraphSize), .indoPakParagraph: true], range: range)
    } else {
        runs.forEach { text.addAttribute(.font, value: indoPakFont(lineSize * inlineSize), range: $0) }
    }
}

private func indoPakFont(_ size: CGFloat) -> UIFont { UIFont(name: FontName.indoPak, size: size) ?? .systemFont(ofSize: size) }
