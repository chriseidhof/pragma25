import Diagrams

extension TextBuffer {
    func attributedString() -> TAttributedString {
        lines.map { line in
            line.map { (char, atts) -> TAttributedString in
                TAttributedString(stringLiteral: String(char))
                    .foregroundColor(atts.color)
                    .background(color: atts.background)
                    .bold(enabled: atts.bold)
            }.joined()
        }.joined(separator: "\n")
    }
}

