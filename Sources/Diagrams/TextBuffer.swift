import SwiftUI

extension Character {
    static var nbsp: Self { " " }
}



public struct TextBuffer {

    public init() { }

    public struct Attributes: Hashable {
        public var color: Color?
        public var background: Color?
        public var bold = false
        public init(color: Color? = nil, background: Color? = nil, bold: Bool = false) {
            self.color = color
            self.bold = bold
            self.background = background
        }
    }

    public var lines: [[(Character, attributes: Attributes)]] = []

    mutating public func render(string: String, at: Point, attributes: Attributes = .init()) {
        let lines = string.split(separator: "\n", omittingEmptySubsequences: false)
        var point = at
        for line in lines {
            renderLine(line, at: point, attributes: attributes)
            point.y += 1
        }
    }

    mutating public func renderLine(_ line: some StringProtocol, at: Point, attributes: Attributes = .init()) {
        var point = at
        fillUpTo(at: at)
        for character in line {
            if lines[point.y].count <= point.x {
                lines[point.y].append((character, attributes))
            } else {
                lines[point.y][point.x] = (character, attributes)
            }
            point.x += 1
        }
    }

    mutating public func fillUpTo(at: Point, color: Color? = nil) {
        // fill the array with spaces
        while lines.count <= at.y {
            lines.append([])
        }
        while lines[at.y].count <= at.x {
            lines[at.y].append((Character.nbsp, .init(color: color)))
        }
    }

    mutating public func render(_ character: Character, at: Point, attributes: Attributes = .init()) {
        fillUpTo(at: at)
        lines[at.y][at.x] = (character, attributes)
    }

    public func render() -> String {
        lines.map { String($0.map { $0.0 }) }.joined(separator: "\n")
    }
}

extension TextBuffer {
    mutating public func renderBox(around rect: Rect, attributes: Attributes = .init()) {
        let point = rect.origin
        let first = "╭" + String(repeating: "─", count: Int(rect.size.width) - 2) + "╮"
        renderLine(first, at: point, attributes: attributes)
        for i in 1..<(rect.size.height - 1) {
            renderLine("│" + String(repeating: " ", count: Int(rect.size.width) - 2) + "│", at: .init(x: rect.origin.x, y: point.y + i), attributes: attributes)
        }
        renderLine("╰" + String(repeating: "─", count: Int(rect.size.width) - 2) + "╯", at: .init(x: rect.origin.x, y: point.y + Int(rect.size.height) - 1), attributes: attributes)
    }
}
