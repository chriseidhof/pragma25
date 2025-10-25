import SwiftUI

public struct Stylesheet {
    public var nodes: [Node.ID: TextBuffer.Attributes] = [:]
    public var edges: [Edge.ID: TextBuffer.Attributes] = [:]

    public init(
        nodes: [Node.ID : TextBuffer.Attributes] = [:],
        edges: [Edge.ID : TextBuffer.Attributes] = [:]
    ) {
        self.nodes = nodes
        self.edges = edges
    }
}

public struct Node: Identifiable, Codable, Sendable {
    public var id: Int
    public var text: String = ""
    public var position: Point = .zero {
        didSet {
            position.x = max(0, position.x)
            position.y = max(0, position.y)
        }
    }

    public init(id: Int, text: String = "", position: Point = .zero, border: Bool = true) {
        self.id = id
        self.text = text
        self.position = position
        self.border = border
    }

    public var border: Bool = true

    var lines: [Substring] {
        text.split(separator: "\n", omittingEmptySubsequences: false)
    }

    public var size: Size {
        let lines = self.lines
        var width = lines.map { $0.count }.max() ?? 0
        var height = lines.count
        if border {
            width += 2
            height += 2
        }
        return Size(width: width, height: height)
    }


    public func render(into buffer: inout TextBuffer, attributes: TextBuffer.Attributes?) {
        _ = self.size
        if self.border {
            var pos2 = position
            if border {
                pos2.x += 1
                pos2.y += 1
            }
            buffer.renderBox(around: frame, attributes: attributes ?? .init())
            buffer.render(string: text, at: pos2, attributes: attributes ?? .init())

            // https://en.wikipedia.org/wiki/Box-drawing_characters
        } else {
            buffer.render(string: text, at: position, attributes: attributes ?? .init())
        }
    }

    public var frame: Rect {
        .init(origin: position, size: size)
    }
}



public struct Edge: Identifiable, Codable, Sendable {
    public var id: Int
    public var source: Node.ID
    public var destination: Node.ID
    public init(id: Int, source: Node.ID, destination: Node.ID) {
        self.id = id
        self.source = source
        self.destination = destination
    }
//    var additionalPoints: [Point] = []
}

public struct ResolvedEdge: Codable, Sendable {
    public var source: Point
    public var destination: Point
    init(source: Point, destination: Point) {
        self.source = source
        self.destination = destination
    }
//    var additionalPoints: [Point] = []
}

extension ResolvedEdge {
    func hitTest(_ point: Point) -> Bool {
        let rect = Rect(
            origin: source,
            size: Size(width: destination.x-source.x, height: destination.y-source.y)
        ).normalized
        return rect.contains(point)
    }

    func render(in buffer: inout TextBuffer, attributes: TextBuffer.Attributes) {
        var pos = source
        while pos.y < destination.y {
            buffer.render("│", at: pos, attributes: attributes)
            pos.y += 1
        }
        let toTheRight = destination.x > pos.x
        if pos.x != destination.x {
            // render corner
            buffer.render(toTheRight ? "╰" : "╯", at: pos, attributes: attributes)
            pos.x += toTheRight ? 1 : -1
        }
        while pos.x != destination.x {
            if pos.y == destination.y {
                buffer.render("─", at: pos, attributes: attributes)
            } else {
                buffer.render(" ", at: pos, attributes: attributes)
            }
            pos.x += toTheRight ? 1 : -1
        }
        if source.x == destination.x {
            buffer.render("│", at: pos, attributes: attributes)
        } else {
            // render corner
            buffer.render(toTheRight ? "╮" : "╭" , at: pos, attributes: attributes)
        }

    }
}

public struct Graph: Codable {
    public var nodes: [Node] = []
    public var edges: [Edge] = []
    public init(nodes: [Node] = [], edges: [Edge] = []) {
        self.nodes = nodes
        self.edges = edges
    }
}


extension Graph {
    var nextFreeId: Int {
        let allIDs = Set(nodes.map { $0.id })
        return (0...).first {
            !allIDs.contains($0)
        }!
    }

    var nextFreeEdgeId: Int {
        let allIDs = Set(edges.map { $0.id })
        return (0...).first { !allIDs.contains($0) }!
    }

    func renderNodes(stylesheet: Stylesheet, into buffer: inout TextBuffer)  {
        for node in nodes {
            node.render(into: &buffer, attributes: stylesheet.nodes[node.id])
        }
    }

    public subscript(node: Node.ID) -> Node? {
        get {
            nodes.first { $0.id == node }
        }
        set {
            if let newValue {
                let index = nodes.firstIndex(where: { $0.id == node})!
                nodes[index] = newValue
            }
        }

    }

    func renderEdges(into buffer: inout TextBuffer, stylesheet: Stylesheet) {
        for edge in edges {
            resolve(edge: edge).render(in: &buffer, attributes: stylesheet.edges[edge.id] ?? .init())
        }
    }

    func resolve(edge: Edge) -> ResolvedEdge {
        let source = self[edge.source]!
        let target = self[edge.destination]!
        var start = source.frame.bottom
        start.y += 1
        var end = target.frame.top
        end.y -= 1
        return ResolvedEdge(source: start, destination: end)
    }

    public func render(stylesheet: Stylesheet = .init()) -> TextBuffer {
        var buffer = TextBuffer()
        renderEdges(into: &buffer, stylesheet: stylesheet)
        renderNodes(stylesheet: stylesheet, into: &buffer)
        return buffer
    }

    mutating func remove(_ node: Node) {
        edges.removeAll { $0.destination == node.id || $0.source == node.id }
        nodes.removeAll { $0.id == node.id }
    }

    var visuallySorted: [Node] {
        nodes.sorted { l, r in
            if l.position.y < r.position.y { return true }
            if l.position.y > r.position.y { return false }
            return l.position.x < r.position.x
        }
    }

    public func nextNode(after: Node.ID) -> Node.ID? {
        let ids = visuallySorted.map { $0.id }
        let ix = ids.firstIndex(where: { $0 == after })
        guard let ix, ix + 1 < ids.endIndex else { return nil }
        return ids[ix + 1]
    }

    public func nextNode(before: Node.ID) -> Node.ID? {
        let ids = visuallySorted.map { $0.id }
        let ix = ids.lastIndex(where: { $0 == before })
        guard let ix, ix > 0 else { return nil }
        return ids[ix - 1]
    }
}

struct TextBufferView: View {
    var buffer: TextBuffer
    var onTap: ((Point) -> ())? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(0..<buffer.lines.count) { lineIx in
                let line = buffer.lines[lineIx]
                HStack(alignment: .top, spacing: 0) {
                    if line.count == 0 {
                        Text(" ")
                    }
                    ForEach(0..<line.count) { charIx in
                        let char = line[charIx]
                        Text(String(char.0))
                            .foregroundStyle(char.attributes.color ?? .primary)
                            .contentShape(.rect)
                            .onTapGesture {
                                onTap?(Point(x: charIx, y: lineIx))
                            }
//                            .border(Color.red)
                    }
                }
                .id(line.count)
            }
        }
        .monospaced()
        .id(buffer.lines.count)
        .copyable([buffer.render()])
    }
}

enum HitTestResult {
    case node(Node)
}

extension Graph {
    func hitTest(_ point: Point) -> Node? {
        nodes.last { $0.frame.contains(point) }
    }

    func hitTestEdges(point: Point) -> Edge? {
        for e in edges {
            if resolve(edge: e).hitTest(point) { return e }
        }
        return nil
    }
}

extension Set {
    subscript(contains el: Element) -> Bool {
        get { contains(el) }
        set {
            if newValue {
                insert(el)
            } else {
                remove(el)
            }
        }
    }
}


let node0 = Node(id: 1, text: "Hello", position: .init(x: 0, y: 0), border: true)

var sample: Graph { Graph(nodes: [
    node0,
], edges: [
])
}
//
//#Preview {
//    @Previewable @State var model = EditableGraph(graph: sample)
//    GraphView(model: $model)
//}
