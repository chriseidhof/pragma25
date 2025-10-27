import Foundation


protocol Step {
    mutating func onStart(context: inout Context)
    mutating func onDone(context: inout Context)
    mutating func render(time: TimeInterval, context: inout Context)
    mutating func handleKeyPress(_ key: Key, context: inout Context) -> KeyHandled
    var done: Bool { get }
}

enum KeyHandled {
    case handled
    case ignored
}

extension Step {
    mutating func onStart(context: inout Context) { }
    mutating func onDone(context: inout Context) { }
    mutating func render(time: TimeInterval, context: inout Context) { }
    mutating func handleKeyPress(_ key: Key, context: inout Context) -> KeyHandled { .ignored }
}

@resultBuilder
enum StepBuilder {
    static func buildPartialBlock<S: Step>(first: S) -> [any Step] {
        return [first]
    }

    static func buildPartialBlock(first: [any Step]) -> [any Step] {
        return first
    }

    static func buildPartialBlock(accumulated: [any Step], next: any Step) -> [any Step] {
        return accumulated + [next]
    }

    static func buildPartialBlock(accumulated: [any Step], next: [any Step]) -> [any Step] {
        return accumulated + next
    }

    static func buildEither(first component: [any Step]) -> [any Step] {
        component
    }

    static func buildEither(second component: [any Step]) -> [any Step] {
        component
    }

}
