// This is specific to SwiftUI

public struct InvalidationState {
    public var outOfDate: Set<Edge.ID> = []
    public var potentiallyInvalid: Set<Node.ID>
    public init(outOfDate: Set<Edge.ID> = [], potentiallyInvalid: Set<Node.ID> = []) {
        self.outOfDate = outOfDate
        self.potentiallyInvalid = potentiallyInvalid
    }
}

public struct InvalidationStep {
    public var text: String
    public var state: InvalidationState
    public var evaluationFocus: Node.ID? = nil
    public init(text: String, focus: Node.ID? = nil, state: InvalidationState) {
        self.text = text
        self.state = state
        self.evaluationFocus = focus
    }
}

extension Graph {
    func outgoingEdges(for node: Node.ID) -> [Edge] {
        edges.filter { $0.source == node }
    }

    func incomingEdges(for node: Node.ID) -> [Edge] {
        edges.filter { $0.destination == node }
    }

    public func invalidate(node: Node.ID, state: inout InvalidationState) {
        var potentiallyInvalidQueue: Set<Node.ID> = []
        for edge in outgoingEdges(for: node ) {
            state.outOfDate.insert(edge.id)
            potentiallyInvalidQueue.insert(edge.destination)
        }
        while !potentiallyInvalidQueue.isEmpty {
            let node = potentiallyInvalidQueue.removeFirst()
            state.potentiallyInvalid.insert(node)
            for edge in outgoingEdges(for: node) {
                potentiallyInvalidQueue.insert(edge.destination)
            }
        }
    }

    public func request(node: Node.ID, currentState: InvalidationState) -> [InvalidationStep] {
        var result: [InvalidationStep] = []
        var state = currentState
        evaluateIfNeeded(node: node, steps: &result, state: &state)
        result.append(.init(text: "Done.", state: state))
        return result
    }

//    subscript(node node: Node.ID) -> Node! {
//        nodes.first { $0.id == node }
//    }

    public enum EvaluationResult {
        case alreadyUpToDate
        case reevaluated
    }

    public func evaluateIfNeeded(node: Node.ID, steps: inout [InvalidationStep], state: inout InvalidationState) -> EvaluationResult {
        guard state.potentiallyInvalid.contains(node) else {
            return .alreadyUpToDate
        }

        let incoming = edges.filter { $0.destination == node }

        steps.append(.init(text: "Bringing dependencies up-to-date", focus: node, state: state))

        for edge in incoming {
            _ = evaluateIfNeeded(node: edge.source, steps: &steps, state: &state)
        }

        let dirtyIncomingEdges = state.outOfDate.intersection(incoming.map { $0.id })
        if dirtyIncomingEdges.isEmpty {
            return .alreadyUpToDate
        }

        state.outOfDate.subtract(incoming.map { $0.id })
        steps.append(.init(text: "Re-evaluating", focus: node, state: state))

        // mark outgoing edges as dirty
        for edge in outgoingEdges(for: node) {
            state.outOfDate.insert(edge.id)
        }

        state.potentiallyInvalid.remove(node)
        steps.append(.init(text: "Re-evaluated", focus: nil, state: state))
        /*
         */

        return .reevaluated

//        var copy = currentStep
//        var dirty = false
//        for edge in i {
//            if currentStep.outOfDate.contains(edge) {
//                dirty = true
//            }
//        }
//
//        return dirty ? .reevaluated : .alreadyUpToDate

        /*

        if currentStep.outOfDate.intersection(i).isEmpty {
            // no dirty incoming edges
            steps.append(.init(text: "All incoming edges are clean.", focus: node, state: currentStep))
            return
        } else {
            // first, make sure all incoming nodes are up-to-date


            // dirty incoming edges
            steps.append(.init(text: "There are incoming dirty edges", focus: node, state: copy))
            // first, bring all incoming edges up to date, then reevaluate
            // todo
            copy = steps.last!.state
            copy.potentiallyInvalid.remove(node)
            steps.append(.init(text: "There are incoming dirty edges", focus: node, state: copy))
        }
         */
    }
}
