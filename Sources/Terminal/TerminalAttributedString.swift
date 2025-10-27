import SwiftUI

struct GlobalSettings {
    var attributed: Bool = true

    static let shared = GlobalSettings()
}

struct TAttributedString: Hashable {
    var pieces: [AttributedStringPiece] = []
    var length: Int {
        pieces.reduce(0, { $0 + $1.length })
    }

    func render() -> String {
        pieces.map { $0.render() }.joined()
    }

    func renderStateful(state: inout Attributes) -> String {
        var currentState: Attributes = .init()
        var result: String = ""
        for piece in pieces {
            result.append(piece.render(state: &currentState))
        }
        return result
        // reset attributes
    }

    func plainText() -> String {
        pieces.map { $0.string }.joined()
    }

    static func +(lhs: TAttributedString, rhs: TAttributedString) -> TAttributedString {
        var copy = lhs
        copy.pieces.append(contentsOf: rhs.pieces)
        return copy
    }

    static func += (lhs: inout TAttributedString, rhs: TAttributedString) {
        lhs.pieces.append(contentsOf: rhs.pieces)
    }
}

extension TAttributedString: ExpressibleByStringLiteral {
    init(stringLiteral value: String) {
        pieces = [AttributedStringPiece(string: value)]
    }

    init(_ value: String) {
        pieces = [AttributedStringPiece(string: value)]
    }
}

extension TAttributedString {
    func foregroundColor(_ color: SwiftUI.Color? = nil) -> TAttributedString {
        guard let color else { return self }
        var copy = self
        for i in copy.pieces.indices {
            if copy.pieces[i].attributes.foregroundColor == nil {
                copy.pieces[i].attributes.foregroundColor = color.terminalColor()
            }
        }
        return copy
    }

    func background(color: SwiftUI.Color?) -> TAttributedString {
        guard let color else { return self }
        var copy = self
        for i in copy.pieces.indices {
            if copy.pieces[i].attributes.backgroundColor == nil {
                copy.pieces[i].attributes.backgroundColor = color.terminalColor()
            }
        }
        return copy
    }

    func bold(enabled: Bool = true) -> TAttributedString {
        guard enabled else { return self }
        var copy = self
        for i in copy.pieces.indices {
            copy.pieces[i].attributes.bold = true
        }
        return copy
    }
}

struct Attributes: Hashable {
    var foregroundColor: TerminalColor?
    var backgroundColor: TerminalColor?
    var bold: Bool = false

    func render() -> String {
        var result = ""
        if let f = foregroundColor {
            result.append(f.asForeground)
        }
        if let b = backgroundColor {
            result.append(b.asBackground)
        }
        if bold {
            result.append("\u{1B}[1m")
        }
        return result
    }
}

struct AttributedStringPiece: Hashable {
    var attributes = Attributes()
    var string: String

    var length: Int { string.count }

    func render() -> String {
        guard GlobalSettings.shared.attributed else {
            return string
        }
        let a = attributes.render()
        if a.isEmpty {
            return string
        } else {
            var result = ""
            result += a
            result += string
            // reset attributes
            result += "\u{1B}[0m"
            return result
        }
    }

    func render(state: inout Attributes) -> String {
        var result = ""
        if attributes.bold && !state.bold {
            result += "\u{1B}[1m"
        } else if !attributes.bold && state.bold {
            result += "\u{1B}[0m"
            state.foregroundColor = nil
            state.backgroundColor = nil
        }
        // if we need to reset, reset
        if attributes.foregroundColor == nil && state.foregroundColor != nil ||  attributes.backgroundColor == nil && state.backgroundColor != nil {
            result += "\u{1B}[0m"
            state.foregroundColor = nil
            state.backgroundColor = nil
        }
        if let a = attributes.foregroundColor, a != state.foregroundColor {
            result += a.asForeground
        }
        if let b = attributes.backgroundColor, b != state.backgroundColor {
            result += b.asBackground
        }

        result += string
        state = attributes
        return result
    }

    func prefix(_ maxLength: Int) -> Self {
        var copy = self
        copy.string = String(copy.string.prefix(maxLength))
        return copy
    }
}

struct TerminalColor: Hashable {
    var red, green, blue: Int

    var asForeground: String {
        "\u{1B}[38;2;\(red);\(green);\(blue)m"
    }

    var asBackground: String {
        "\u{1B}[48;2;\(red);\(green);\(blue)m"
    }
}

extension SwiftUI.Color {
    func terminalColor() -> TerminalColor {
        var env = EnvironmentValues()
        env.colorScheme = .dark
        let resolved = self.resolve(in: env)
        return TerminalColor(
            red: Int(resolved.red * 255),
            green: Int(resolved.green * 255),
            blue: Int(resolved.blue * 255)
        )
    }
}

extension [TAttributedString] {
    func joined(separator: TAttributedString = "") -> TAttributedString {
        guard let f = first else { return "" }
        if separator == "" { return dropFirst().reduce(f, +) }
        return dropFirst().reduce(f, { $0 + separator + $1 })
    }
}

extension TAttributedString {
    func prefix(_ maxLength: Int) -> TAttributedString {
        var result = TAttributedString()
        for i in 0..<pieces.count {
            if result.length >= maxLength { return result }
            let piece = pieces[i].prefix(maxLength-result.length)
            result.pieces.append(piece)
        }
        return result
    }
}
