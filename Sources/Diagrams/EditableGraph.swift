import SwiftUI

public struct EditableGraph {
    var graph: Graph = sample
    var selection: Set<Node.ID> = []
    var modifiers: EventModifiers = []
    var addingEdgeFrom: Node.ID?

    mutating func tap(_ point: Point) {
        if let node = graph.hitTest(point) {
            if let f = addingEdgeFrom {
                let id = graph.nextFreeEdgeId
                graph.edges.append(Edge(id: id, source: f, destination: node.id))
                addingEdgeFrom = nil
            } else if modifiers.contains(.shift) {
                selection[contains: node.id].toggle()
            } else {
                selection = [node.id]
            }
        } else if let edge = graph.hitTestEdges(point: point) {
            print("Edge", edge)
        } else {
            addingEdgeFrom = nil
            selection = []
        }
    }

    mutating func handle(_ key: KeyPress) -> KeyPress.Result {
        switch key.key {
        case .downArrow:
            for id in selection {
                graph[id]!.position.y += 1
            }
            return .handled
        case .upArrow:
            for id in selection {
                graph[id]!.position.y -= 1
            }
            return .handled
        case .rightArrow:
            for id in selection {
                graph[id]!.position.x += 1
            }
            return .handled
        case .leftArrow:
            for id in selection {
                graph[id]!.position.x -= 1
            }
            return .handled
        case .tab:
            if selection.count == 1 {
                let ix = graph.nodes.firstIndex { $0.id == selection.first! }!
                if ix + 1 == graph.nodes.count {
                    selection = [graph.nodes[0].id]
                } else {
                    selection = [graph.nodes[ix+1].id]
                }
            } else {
                selection = [graph.nodes.first!.id]
            }
            return .handled
        default:
            ()
            return .ignored
        }
    }
}

public struct NodeEditor: View {
    @Binding var node: Node
    public init(node: Binding<Node>) {
        self._node = node
    }
    public var body: some View {
        TextEditor(text: $node.text)
        LabeledContent("ID") {
            Text(node.id, format: .number)
                .monospaced()
        }
        HStack {
            TextField("x", value: $node.position.x, format: .number)
            TextField("y", value: $node.position.y, format: .number)
        }
        .textFieldStyle(.roundedBorder)
        Toggle("Border", isOn: $node.border)
    }
}


/*
struct GraphView: View {
    @Binding var model: EditableGraph
    @State var pendingNode = Node(id: 0)

    var body: some View {
        TextBufferView(buffer: model.graph.render(selection: model.selection)) {
            model.tap($0)
        }
        .opacity(model.addingEdgeFrom == nil ? 1 : 0.7)
        .border(.tertiary)
        .fixedSize()
        .onDeleteCommand(perform: {
            print("Delete")
        })
        .contextMenu {
            Button("Copy") {
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(model.graph.render(selection: model.selection).render(), forType: .string)
            }
            Button("Copy JSON") {
                NSPasteboard.general.clearContents()
                var encoder = JSONEncoder()
                encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
                let data = try! encoder.encode(model.graph)
                NSPasteboard.general.setString(String(decoding: data, as: UTF8.self), forType: .string)
            }
        }
        .inspector(isPresented: .constant(true)) {
            Form {
                if model.selection.count == 1, let f = model.selection.first, let _ = model.graph[f] {
                    let binding = Binding(get: { model.graph[f]! }, set: {
                        model.graph[f] = $0
                    })
                    Section("Edit") {
                        NodeEditor(node: binding)
                        if model.addingEdgeFrom == nil {
                            Button("Add Edge") {
                                model.addingEdgeFrom = binding.wrappedValue.id
                            }
                        } else {
                            Button("Cancel Adding Edge") {
                                model.addingEdgeFrom = nil
                            }
                        }
                        Button("Delete") {
                            model.graph.remove(binding.wrappedValue)
                            model.selection.removeAll()
                        }
                    }
                } else {
                    Section("New Node") {
                        NodeEditor(node: $pendingNode)
                        Button("Add") {
                            model.graph.nodes.append(pendingNode)
                            pendingNode = Node(id: model.graph.nextFreeId, text: "")
                        }.disabled(pendingNode.text.isEmpty)
                    }
                }
            }
        }
        .focusable()
        .focusEffectDisabled()
        .onModifierKeysChanged { old, new in
            model.modifiers = new
        }
        .onKeyPress { key in
            model.handle(key)
        }
    }
}
*/
