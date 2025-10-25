import SwiftUI

fileprivate let keywords: Set<String> = [
    "func",
    "extension",
    "class", "struct",
    "import",
    "self",
    "as",
    "in",
    "case",
    "switch",
    "do",
    "if",
    "else",
    "continue",
    "break",
    "return",
    "var",
    "let",
    "nil",
    "true",
    "false",
    "some",
]

let swiftUIKeywords = [
    "View",
    "@State",
    "Button"
]

extension String {
    var highlightColor: Color? {
        if isKeyword { return .pink }
        if swiftUIKeywords.contains(self) { return .cyan }
        return nil
    }
    var isKeyword: Bool { keywords.contains(self) }
    func highlightSwift() -> TAttributedString {
        let separator = /[ \(\)]/
        let pieces = split(separator: separator, omittingEmptySubsequences: false)
        var result = TAttributedString()
        var previousEnd: String.Index? = nil
        for piece in pieces {
            if let previousEnd, piece.startIndex > previousEnd {
                result += TAttributedString(String(self[previousEnd..<piece.startIndex]))
            }
            let pieceStr = String(piece)
            result += TAttributedString(pieceStr)
                .bold(enabled: pieceStr.isKeyword)
                .foregroundColor(pieceStr.highlightColor)
            previousEnd = piece.endIndex
        }
        return result
    }
}
