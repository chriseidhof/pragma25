//

import Foundation
import Diagrams
import SwiftUI

extension Step {
    func waitUntilN() -> some Step {
        self.waitUntil(key: .character("N"))
    }
}

@StepBuilder func dictateAndPromptAndThink(_ text: String) -> [any Step] {
//    ManualBreak()
//        .waitUntilN()
//    FakeDictation()
//        .waitUntilN()
//    PromptTyping(text)
//        .waitUntilN()
    FakeTyping(text)
        .waitUntilN()
    thinking
}

var thinking: some Step {
    TextBoldAnimation(text: "Thinking…")
        .waitUntilN()
}

@StepBuilder
func systemResponseWithDeletion(
    mistake: String,
    actualResponse: String
) -> [any Step] {
    AnimateTyping("• " + mistake, flush: false)
    AnimateTyping("• " + mistake, flush: false, backwards: true)
    systemResponse(.init(actualResponse), animated: true)
}

@StepBuilder
var sampleSteps: [any Step] {
    systemResponse("Ciao! I'm Klaus. I am here to help you with any questions you might have. What can I help you with today?")
    MultipleChoice(choices: [
        "Freestyle Swimming",
        "Conference Organizing",
        "SwiftUI"
    ])
    systemResponse("Okay, we'll dive deep into SwiftUI. No goggles needed.")
    dictateAndPromptAndThink("Can we implement a simple `ContentView` with a `Counter`?")
    systemResponse("My training data is not just pool lap times. There's also lots of SwiftUI:")
    typeSwiftUI(contentView0)
    dictateAndPromptAndThink("What would the `Counter` look like?")
    typeSwiftUI(counter0)
    dictateAndPromptAndThink("Can we run this code?")
    systemResponse("How do you want to run this?")
    MultipleChoice(choices: [
        "As a Mac App",
        "In the Klaus Kode Simulator"
    ])
    systemResponse("Let me quickly vibe-code the simulator...")
    thinking
    FakeSimulator(app: FakeApp0())
        .waitUntilN()
    dictateAndPromptAndThink("What does the attribute graph look like?")
    systemResponse("Here's an interactive diagram that contains the attribute graph for the `ContentView`.")
    GraphStep(graph: contentViewBody0)
    dictateAndPromptAndThink("What does the attribute graph look like when we also include the counter?")
    GraphStep(graph: contentViewWithCounterAndState, invalidate: { node, graph in
        guard node == 4 else { return } // state node
        graph[node]!.text.incrementNumber()
    })
    dictateAndPromptAndThink("Can you add an HStack to the ContentView and include some text?")
    typeSwiftUI(contentView1)
    dictateAndPromptAndThink("Can we run this?")
    FakeSimulator(app: FakeApp1())
        .waitUntilN()
    dictateAndPromptAndThink("What does the attribute graph look like?")
    systemResponse("I've removed the borders for you, so we have a bit more space.")
    GraphStep(graph: contentWithWithHStack, invalidate: { node, graph in
        guard node == 6 else { return } // state node
        graph[node]!.text.incrementNumber()
    })
    dictateAndPromptAndThink("How can the HStack relayout when the `ContentView` body is never executed?")
    systemResponse("That is a great question. This is done through layout computers.")
    dictateAndPromptAndThink("What is a layout computer?")
    systemResponse("Think of layout computers like lane dividers in a swimming pool. They keep everything in the right position.")
    dictateAndPromptAndThink("Enough with the swimming analogies. What does a layout computer do?")
    systemResponse("The layout computer is responsible for positioning and sizing a view.")
    dictateAndPromptAndThink("Please tell me more.")
    systemResponse("\"Leaf\" views such as `Text` have layout computers. But layout modifiers such as `padding` or containers like `HStack` also have layout computers attached.")
    dictateAndPromptAndThink("Can you change the attribute graph to include the layout computers?")
    systemResponse("Assolutamente. I did have to move things around a bit to make more room:")
    GraphStep(graph: contentWithHStackAndLayoutComputer)
    thinking
    systemResponse("Have you thought about showing them how the environment works? It flows through the entire app. Just like water.")
    dictateAndPromptAndThink("Yes, that's a good idea. Grazie, Klaus.")
    systemResponseWithDeletion(mistake: "It's kind of like in swimming...", actualResponse: "Almost... okay, what do you want to see?")
    dictateAndPromptAndThink("Can you show an example of a `ContentView` with just some text so we can see how the environment works?")
    typeSwiftUI(textWithEnvCode)
    dictateAndPromptAndThink("Can we run this?")
    systemResponse("Absolutely. To demonstrate, please switch the color scheme.")
    FakeSimulator(app: FakeApp2(), toggleColorScheme: true)
        .waitUntilN()
    thinking
    systemResponse("Here's the corresponding attribute graph:")
    GraphStep(graph: textWithEnv)
    dictateAndPromptAndThink("Can you add a red foreground color?")
    systemResponse("Rosso! Like the shirts of the Baywatch lifeguards...")
    typeSwiftUI(textWithForegroundCode)
    dictateAndPromptAndThink("What does the attribute graph look like?")
    systemResponse("Here's the corresponding attribute graph:")
    GraphStep(graph: textWithForegroundColor)
    dictateAndPromptAndThink("Do you have any pointers to learn more about the attribute graph?")
    systemResponse("""
    Yes, here you go:
    
    - A System for Efficient and Flexible One-Way Constraint Evaluation in C++
    - https://rensbr.eu/blog/swiftui-attribute-graph/
    - https://github.com/OpenSwiftUIProject/AGDebugKit
    - https://developer.apple.com/videos/play/wwdc2025/306/?time=1226
    - https://chris.eidhof.nl/note/attribute-graph/
    """)
    
}

let contentView0 = """
struct ContentView: View {
    var body: some View {
        Counter()
    }
}
"""

let counter0 = """
struct Counter: View {
    @State var value = 0
    var body: some View {
        Button("\\(value)") {
            value += 1
        }
    }
}
"""

let contentView1 = """
struct ContentView: View {
    var body: some View {
        HStack {
            Text("Value: ")
            Counter()
        }
    }
}
"""

var contentViewBody0: Graph {
    Graph(
        nodes:     [
            Node(id: 1, text: "ContentView", position: .init(x: 0, y: 0), border: true),
            Node(id: 2, text: "body", position: .init(x: 3, y: 4), border: true),
            Node(id: 3, text: "Counter", position: .init(x: 2, y: 8), border: true)
        ],
        edges:     [
            Edge(id: 0, source: 1, destination: 2),
            Edge(id: 1, source: 2, destination: 3)
        ],
    )
}

extension String {
    fileprivate mutating func incrementNumber() {
        // find the number in the string, increment it by 1
        guard let numberString = split(separator: " ").last,
              let number = Int(numberString) else {
            return
        }
        self = replacingOccurrences(of: numberString, with: "\(number + 1)")
    }
}

// todo invalidate
var contentViewWithCounterAndState: Graph {
    Graph(
        nodes:     [
            Node(id: 1, text: "ContentView", position: .init(x: 0, y: 0), border: true),
            Node(id: 2, text: "body", position: .init(x: 3, y: 4), border: true),
            Node(id: 3, text: "Counter", position: .init(x: 2, y: 8), border: true),
            Node(id: 4, text: "@State value: 0", position: .init(x: 12, y: 8), border: true),
            Node(id: 5, text: "body", position: .init(x: 10, y: 12), border: true),
            Node(id: 6, text: "Button", position: .init(x: 9, y: 16), border: true),
        ],
        edges:     [
            Edge(id: 0, source: 1, destination: 2),
            Edge(id: 1, source: 2, destination: 3),
            Edge(id: 3, source: 3, destination: 5),
            Edge(id: 2, source: 4, destination: 5),
            Edge(id: 4, source: 5, destination: 6),
        ],
    )
}

var contentWithWithHStack: Graph {
    Graph(
        nodes:     [
            Node(id: 1, text: "ContentView", position: .init(x: 0, y: 0), border: false),
            Node(id: 2, text: "body", position: .init(x: 3, y: 3), border: false),
            Node(id: 3, text: "HStack", position: .init(x: 2, y: 6), border: false),
            Node(id: 4, text: "Text", position: .init(x: 0, y: 9), border: false),
            Node(id: 5, text: "Counter", position: .init(x: 6, y: 9), border: false),
            Node(id: 6, text: "@State value: 0", position: .init(x: 15, y: 9), border: false),
            Node(id: 7, text: "body", position: .init(x: 13, y: 12), border: false),
            Node(id: 8, text: "Button", position: .init(x: 12, y: 14), border: false)
        ],
        edges:     [
            Edge(id: 0, source: 1, destination: 2),
            Edge(id: 1, source: 2, destination: 3),
            Edge(id: 2, source: 3, destination: 4),
            Edge(id: 3, source: 3, destination: 5),
            Edge(id: 4, source: 5, destination: 7),
            Edge(id: 5, source: 6, destination: 7),
            Edge(id: 6, source: 7, destination: 8)
        ],
    )
}

var contentWithHStackAndLayoutComputer: Graph {
    Graph(
        nodes:     [
            Node(id: 1, text: "ContentView", position: .init(x: 0, y: 0), border: false),
            Node(id: 2, text: "body", position: .init(x: 3, y: 3), border: false),
            Node(id: 3, text: "HStack", position: .init(x: 2, y: 6), border: false),
            Node(id: 4, text: "Text", position: .init(x: 13, y: 9), border: false),
            Node(id: 5, text: "Counter", position: .init(x: 20, y: 9), border: false),
            Node(id: 6, text: "@State value: 0", position: .init(x: 29, y: 9), border: false),
            Node(id: 7, text: "body", position: .init(x: 27, y: 11), border: false),
            Node(id: 8, text: "Button", position: .init(x: 30, y: 13), border: false),
            Node(id: 9, text: "layoutComputer", position: .init(x: 8, y: 15), border: false),
            Node(id: 10, text: "layoutComputer", position: .init(x: 26, y: 15), border: false),
            Node(id: 11, text: "layoutComputer", position: .init(x: 17, y: 18), border: false)
        ],
        edges:     [
            Edge(id: 0, source: 1, destination: 2),
            Edge(id: 1, source: 2, destination: 3),
            Edge(id: 2, source: 3, destination: 4),
            Edge(id: 3, source: 3, destination: 5),
            Edge(id: 4, source: 5, destination: 7),
            Edge(id: 5, source: 6, destination: 7),
            Edge(id: 6, source: 7, destination: 8),
            Edge(id: 7, source: 4, destination: 9),
            Edge(id: 8, source: 8, destination: 10),
            Edge(id: 9, source: 3, destination: 11),
            Edge(id: 10, source: 9, destination: 11),
            Edge(id: 11, source: 10, destination: 11)
        ],
    )
}

let textWithEnvCode = """
struct ContentView: View {
    var body: some View {
        Text("Ciao Mondo")
    }
}
"""

var textWithEnv: Graph {
    Graph(
        nodes:     [
            Node(id: 1, text: "ContentView", position: .init(x: 0, y: 0), border: false),
            Node(id: 2, text: "body", position: .init(x: 3, y: 3), border: false),
            Node(id: 3, text: "Text", position: .init(x: 14, y: 6), border: false),
            Node(id: 4, text: "RootEnvironment", position: .init(x: 17, y: 2), border: false)
        ],
        edges:     [
            Edge(id: 0, source: 1, destination: 2),
            Edge(id: 1, source: 2, destination: 3),
            Edge(id: 2, source: 4, destination: 3)
        ],
    )
}

let textWithForegroundCode = """
struct ContentView: View {
    var body: some View {
        Text("Ciao Mondo")
            .foregroundStyle(.red)
    }
}
"""

var textWithForegroundColor: Graph {
    Graph(
        nodes:     [
            Node(id: 1, text: "ContentView", position: .init(x: 0, y: 0), border: false),
            Node(id: 2, text: "body", position: .init(x: 3, y: 3), border: false),
            Node(id: 3, text: "Text", position: .init(x: 23, y: 12), border: false),
            Node(id: 4, text: "RootEnvironment", position: .init(x: 17, y: 2), border: false),
            Node(id: 5, text: "foregroundColor", position: .init(x: 9, y: 6), border: false),
            Node(id: 6, text: "ModifiedEnvironment", position: .init(x: 27, y: 9), border: false)
        ],
        edges:     [
            Edge(id: 0, source: 1, destination: 2),
            Edge(id: 2, source: 4, destination: 5),
            Edge(id: 3, source: 5, destination: 3),
            Edge(id: 1, source: 2, destination: 5),
            Edge(id: 4, source: 5, destination: 6),
            Edge(id: 5, source: 6, destination: 3)
        ],
    )
}
