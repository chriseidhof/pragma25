import Foundation
import SwiftUI

struct FlushOutput: Step {
    var message: TAttributedString
    var done: Bool = false

    mutating func onStart(context: inout Context) {
        context.output.writePersistent(message)
        context.output.writePersistent("")
        done = true
    }
}

func systemResponse(_ text: TAttributedString, animated: Bool = false) -> any Step {
    let str = "• " + text
    if animated {
        return AnimateTyping(str)
    } else {
        return FlushOutput(message: str)
    }
}

func systemResponseAndDelete(_ text: TAttributedString) -> some Step {
    AnimateTypingPieceByPiece("• " as TAttributedString + text)
}

struct DebugStep: Step {
    var done = false
    
    func render(time: TimeInterval, context: inout Context) {
        context.output.write("Debug line 1")
    }
}

struct AnimateTypingPieceByPiece: Step {
    var startTime: Date? = nil
    var text: TAttributedString
    var done = false
    var timePerPiece: TimeInterval = 0.05

    init(_ text: TAttributedString) {
        self.text = text
    }

    mutating func onStart(context: inout Context) {
        startTime = Date.now
    }

    func onDone(context: inout Context) {
        context.output.writePersistent(text)
        context.output.writePersistent("")
    }

    mutating func render(time: TimeInterval, context: inout Context) {
        guard !done, let s = startTime else { return }
        let time = Date.now.timeIntervalSince(s)
        let length = Int(time / timePerPiece)
        var attString = TAttributedString(pieces: Array(text.pieces.prefix(length)))
        done = length > text.pieces.count
        if !done {
            attString += "❘"
        }
        context.output.write(attString)
    }
}

struct AnimateTyping: Step {
    var startTime: Date? = nil
    var text: TAttributedString
    var done = false
    var flush: Bool = true
    var timePerCharacter: TimeInterval = 0.05
    var backwards: Bool = false

    init(_ text: String, flush: Bool = true, backwards: Bool = false) {
        self.text = .init(text)
        self.flush = flush
        self.backwards = backwards
    }

    init(_ text: TAttributedString, flush: Bool = true, backwards: Bool = false) {
        self.text = text
        self.flush = flush
        self.backwards = backwards
    }

    mutating func onStart(context: inout Context) {
        startTime = Date.now
    }

    mutating func render(time: TimeInterval, context: inout Context) {
        guard !done, let s = startTime else { return }
        let time = Date.now.timeIntervalSince(s)
        let length = Int(time / timePerCharacter)
        let prefixLength = backwards ? text.length - length : length
        context.output.write(text.prefix(prefixLength))
        if length > text.length {
            done = true
            if flush {
                context.output.writePersistent(text)
                context.output.writePersistent("")
            }
        }
    }
}

struct FakeTyping: Step {
    var startTime: Date? = nil
    var prompt: String
    var done = false
    var count = 0

    init(_ prompt: String) {
        self.prompt = prompt
    }

    mutating func onStart(context: inout Context) {
        startTime = Date.now
    }

    func onDone(context: inout Context) {
        context.output.writePersistent("> " + TAttributedString( prompt).background(color: Color(white: 0.2)))
        context.output.writePersistent("")
        context.appState.prompt = ""
    }

    mutating func render(time: TimeInterval, context: inout Context) {
        guard let s = startTime else { return }
        context.appState.prompt = String(prompt.prefix(count))
//        context.output.write("\(count)/\(prompt.count)")
    }

    mutating func handleKeyPress(_ key: Key, context: inout Context) -> KeyHandled {
        if case .character(let character) = key, character.isLetter, character.isLowercase {
            count += 1
            return .handled
        }

        if count >= prompt.count, key == .character("\n") {
            done = true
//            context.output.writePersistent("DONE")
            return .handled
        }

        return .ignored
    }
}

struct PromptTyping: Step {
    var startTime: Date? = nil
    var prompt: String
    var done = false
    var timePerCharacter: TimeInterval = 0.05

    init(_ prompt: String) {
        self.prompt = prompt
    }

    mutating func onStart(context: inout Context) {
        startTime = Date.now
    }

    func onDone(context: inout Context) {
        context.output.writePersistent("> " + TAttributedString( prompt).background(color: Color(white: 0.2)))
        context.output.writePersistent("")
        context.appState.prompt = ""
    }

    mutating func render(time: TimeInterval, context: inout Context) {
        guard !done, let s = startTime else { return }
        let time = Date.now.timeIntervalSince(s)
        let length = Int(time / timePerCharacter)
        context.appState.prompt = String(prompt.prefix(length))
        if length > prompt.count {
            done = true
        }
    }
}

struct FakeDictation: Step {
    var done = false

    mutating func onStart(context: inout Context) {
        context.appState.dictation = true
    }

    func onDone(context: inout Context) {
        context.appState.dictation = false
    }
}

struct ManualBreak: Step {
    var done = false
}

struct TextBoldAnimation: Step {
    var text: String
    var speed = 0.16 // per character
    var done: Bool = false

    func render(time: TimeInterval, context: inout Context) {
        var result: TAttributedString = ""
        let chars = Array(text)
        let step = Int(time / speed) % chars.count
        for i in chars.indices {
            let char = chars[i]
            let piece = TAttributedString(stringLiteral: "\(char)")
            if i == step {
                result += piece.bold()
            } else {
                result += piece
            }
        }
        context.output.write(result)
    }
}

struct MultipleChoice: Step {
    var choices: [String]
    var current: Int = 0
    var done = false

    var text: TAttributedString {
        var result: [TAttributedString] = []
        for i in choices.indices {
            let choice = choices[i]
            let isSelected = i == current
            let prefix = isSelected ? "❯" : " "
            result.append(TAttributedString(prefix).foregroundColor(isSelected ? .green : nil) +
               TAttributedString(" \(i). ").foregroundColor(.gray) +
            TAttributedString(choice).foregroundColor(isSelected ? .green : nil)
                          )
        }
        return result.joined(separator: "\n")

    }

    func render(time: TimeInterval, context: inout Context) {
        context.output.write("")
        context.output.write(text)
        context.output.write("")
    }

    func onDone(context: inout Context) {
        context.output.writePersistent(text)
        context.output.writePersistent("")
    }

    mutating func handleKeyPress(_ key: Key, context: inout Context) -> KeyHandled {
        if key == .up {
            current = max(0, current-1)
            return .handled
        } else if key == .down {
            current = min(choices.count-1, current+1)
            return .handled
        } else if key == .character("\n") {
            done = true
            return .handled
        }
        return .ignored
    }
}

struct Duration<S: Step>: Step {
    var step: S
    var duration: TimeInterval
    var done = false
    var startTime: Date? = nil

    mutating func onStart(context: inout Context) {
        step.onStart(context: &context)
        startTime = Date.now
    }

    mutating func onDone(context: inout Context) {
        step.onDone(context: &context)
    }

    mutating func render(time: TimeInterval, context: inout Context) {
        step.render(time: time, context: &context)
        if Date.now.timeIntervalSince(startTime!) >= duration {
            done = true
        }
    }

    mutating func handleKeyPress(_ key: Key, context: inout Context) -> KeyHandled {
        step.handleKeyPress(key, context: &context)
    }
}

struct WaitUntilKey<S: Step>: Step {
    var step: S
    var key: Key
    var _done = false

    var done: Bool {
        _done || step.done
    }

    mutating func onStart(context: inout Context) {
        step.onStart(context: &context)
    }

    mutating func onDone(context: inout Context) {
        step.onDone(context: &context)
    }

    mutating func render(time: TimeInterval, context: inout Context) {
        step.render(time: time, context: &context)
    }

    mutating func handleKeyPress(_ key: Key, context: inout Context) -> KeyHandled {
        if key == self.key {
            _done = true
            return .handled
        }
        return step.handleKeyPress(key, context: &context)
    }
}

extension Step {
    func duration(_ t: TimeInterval) -> Duration<Self> {
        .init(step: self, duration: t)
    }

    func waitUntil(key: Key) -> WaitUntilKey<Self> {
        .init(step: self, key: key)
    }
}


func typeSwiftUI(_ string: String) -> some Step {
//    AnimateTyping(string.indent())
    let highlighted = string
        .indent()
        .highlightSwift()
    return AnimateTypingPieceByPiece(highlighted)
        .waitUntilN()
}

extension String {
    func indent() -> String {
        return split(separator: "\n", omittingEmptySubsequences: false)
            .map { "    \($0)"}
            .joined(separator: "\n")
    }
}
