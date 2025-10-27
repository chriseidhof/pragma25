import Foundation
import Diagrams

struct GraphStep: Step {
    var graph: Graph
    var invalidate: ((_ focus: Node.ID, _ graph: inout Graph) -> ())?
    var done = false
    var selection: Set<Node.ID> = []
    var invalid: InvalidationState = .init()
    var steps: [InvalidationStep] = []
    var stepText: String = ""
    var evaluationFocus: Node.ID?
    var newlines = 0

    var stylesheet: Stylesheet {
        var s = Stylesheet()
        for sel in selection {
            s.nodes[sel] = TextBuffer.Attributes(color: .blue, bold: true)
        }
        for e in invalid.outOfDate {
            s.edges[e, default: .init()].color = .red
        }
        for p in invalid.potentiallyInvalid {
            s.nodes[p, default: .init()].color = .gray
        }
        if let evaluationFocus {
            s.nodes[evaluationFocus, default: .init()].color = .orange
        }
        return s
    }

    var status: String {
        var result = [
            "<Tab>: focus.",
            "i: invalidate.",
            "r: recompute."
        ].joined(separator: " ")
        if steps.count > 0 {
            result.append(" \(steps.count) steps remaining.")
        }
        return result
    }

    mutating func onStart(context: inout Context) {
    }

    mutating func onDone(context: inout Context) {
        context.appState.status = ""
        let str = graph.render(stylesheet: stylesheet).attributedString().plainText()
        context.output.writePersistent(str)
        context.output.writePersistent("")
    }

    mutating func render(time: TimeInterval, context: inout Context) {
        for _ in 0..<newlines {
            context.output.write("")
        }
        context.appState.status = status
        let str = graph.render(stylesheet: stylesheet).attributedString()
        context.output.write(str)
        context.output.write(stepText)
    }

    mutating func handleKeyPress(_ key: Key, context: inout Context) -> KeyHandled {
        switch key {
        case .character("\n"):
            newlines += 1
            return .handled
        case .tab:
            if selection.isEmpty {
                if let f = graph.nodes.first?.id {
                    selection = [f]
                }
            } else {
                if let f = selection.first, let n = graph.nextNode(after: f) {
                    selection = [n]
                } else {
                    selection = []
                }
            }
            return .handled
        case .shiftTab:
            if selection.isEmpty {
                if let f = graph.nodes.last?.id {
                    selection = [f]
                }
            } else {
                if let f = selection.first, let n = graph.nextNode(before: f) {
                    selection = [n]
                } else {
                    selection = []
                }
            }
            return .handled
        case .character("N"):
            if steps.isEmpty {
                done = true
            } else {
                let step = steps.removeFirst()
                stepText = step.text
                evaluationFocus = step.evaluationFocus
                invalid = step.state
            }
            return .handled
        case .character("i"):
            guard selection.count == 1 else { return .ignored }
            graph.invalidate(node: selection.first!, state: &invalid)
            if let invalidate {
                invalidate(selection.first!, &graph)
            }
            return .handled
        case .character("r"):
            guard selection.count == 1 else { return .ignored }
            steps = graph.request(node: selection.first!, currentState: invalid)
            selection = []
            return .handled
        default:
            return .ignored
        }
    }

}
