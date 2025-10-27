import Foundation
import Diagrams
import SwiftUI

struct AppEnvironment {
    var foregroundColor: Color
    var backgroundColor: Color

    var attributes: TextBuffer.Attributes {
        .init(color: foregroundColor, background: backgroundColor, bold: false)
    }
}

struct FakeSimulator<App: FakeApp>: Step {
    var done = false
    var app: App
    var colorScheme: ColorScheme = .dark
    var toggleColorScheme = false

    init(app: App, colorScheme: ColorScheme = .dark, toggleColorScheme: Bool = false) {
        self.app = app
        self.colorScheme = colorScheme
        self.toggleColorScheme = toggleColorScheme
    }

    func onStart(context: inout Context) {
        app.onStart(context: &context)
    }


    var status: String {
        var result = [
            "↵: tap",
        ]

        if toggleColorScheme {
            result.append("c: color scheme.")
        }

        return result.joined(separator: " ")
    }

    mutating func run() -> TAttributedString {
        var tb = TextBuffer()
        let size = Diagrams.Size(width: 24, height: 24)
        let bgColor = self.colorScheme == .dark ? Color.black : Color.white
        let foregroundColor = self.colorScheme == .dark ? Color.white : Color.black
        let environment = AppEnvironment(foregroundColor: foregroundColor, backgroundColor: bgColor)
        tb.renderBox(around: Diagrams.Rect(origin: .zero, size: size), attributes: .init(color: foregroundColor, background: bgColor))
        let timeStr = Date.now.formatted(date: .omitted, time: .shortened)
        let status = "\(timeStr)"
        tb.render(string: status, at: .init(x: size.width - status.count - 1, y: 1), attributes: .init(color: .gray, background: bgColor))
        app.render(in: size, buffer: &tb, environment: environment)
        return tb.attributedString()
    }

    mutating func onDone(context: inout Context) {
        context.output.writePersistent(run().plainText())
        context.output.writePersistent("")
        context.appState.status = ""
    }

    mutating func render(time: TimeInterval, context: inout Context) {
        context.output.write(run())
        context.output.write("")
        context.appState.status = status

    }


    mutating func handleKeyPress(_ key: Key, context: inout Context) -> KeyHandled {
        if toggleColorScheme, key == .character("c") {
            colorScheme = (colorScheme == .dark) ? .light : .dark
            return .handled
        } else {
            return app.handleKeyPress(key, context: &context)
        }
    }
}

protocol FakeApp {
    mutating func render(in size: Diagrams.Size, buffer: inout TextBuffer, environment: AppEnvironment)
    mutating func handleKeyPress(_ key: Key, context: inout Context) -> KeyHandled
    mutating func onStart(context: inout Context)
}

extension FakeApp {
    func handleKeyPress(_ key: Key, context: inout Context) -> KeyHandled {
        return .ignored
    }

    func onStart(context: inout Context) { }
}

struct FakeApp0: FakeApp {
    var value = 0
    var enableLogging = false

    mutating func render(in size: Diagrams.Size, buffer: inout TextBuffer, environment: AppEnvironment) {
        let text = "\(value)"
        let x = (size.width - text.count) / 2
        let y = (size.height - 1) / 2
        var atts = environment.attributes
        atts.color = .white
        atts.background = .blue
        buffer
            .render(string: text, at: .init(x: x, y: y), attributes: atts)
    }

    mutating func handleKeyPress(_ key: Key, context: inout Context) -> KeyHandled {
        if key == .character("\n") {
            value += 1
            if enableLogging {
                context.output.writePersistent("Button tapped, value: \(value)")
            }
            return .handled
        }
        return .ignored
    }
}

struct FakeApp1: FakeApp {
    var value = 0
    var logging = false

    mutating func render(in size: Diagrams.Size, buffer: inout TextBuffer, environment: AppEnvironment) {
        let text0 = "Value: "
        let valueText = "\(value)"
        let text = text0 + valueText
        let x = (size.width - text.count) / 2
        let y = (size.height - 1) / 2
        let buttonX = x + text0.count
        var atts = environment.attributes
        buffer
            .render(string: text0, at: .init(x: x, y: y), attributes: atts)
        var buttonAtts = atts
        buttonAtts.background = .blue
        buffer
            .render(string: valueText, at: .init(x: buttonX, y: y), attributes: buttonAtts)
    }

    mutating func handleKeyPress(_ key: Key, context: inout Context) -> KeyHandled {
        if key == .character("\n") {
            value += 1
            return .handled
        }
        return .ignored
    }

    func onStart(context: inout Context) {
        if logging {
            context.output.writePersistent("View Appeared")
        }
    }
}

struct FakeApp2: FakeApp {
    var logging = false

    mutating func render(in size: Diagrams.Size, buffer: inout TextBuffer, environment: AppEnvironment) {
        let text0 = "Ciao Mondo!"
        let text = text0
        let x = (size.width - text.count) / 2
        let y = (size.height - 1) / 2
        buffer
            .render(string: text0, at: .init(x: x, y: y), attributes: environment.attributes)
    }

    mutating func handleKeyPress(_ key: Key, context: inout Context) -> KeyHandled {
        return .ignored
    }

    func onStart(context: inout Context) {
        if logging {
            context.output.writePersistent("View Appeared")
        }
    }
}
