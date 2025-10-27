import Darwin
import Foundation
import SwiftUI

struct Context {
    var appState: AppState
    var output: Output
}

struct AppState {
    var prompt: String = ""
    var dictation: Bool = false
    var status: String = ""
    var useEscapeCodes: Bool = true
}

struct VoiceAnimation {
    let duration: TimeInterval = 0.3

    func render(time: TimeInterval, output: inout Output) {
        let progress = (time / duration)
        let step = Int(progress) % 3
        let blank = "○"
        let fill = "●"
        let dots: [String] = switch step {
        case 0: [fill, blank, blank]
        case 1: [blank, fill, blank]
        case 2: [blank, blank, fill]
        default: []
        }
        let str = "🎤" +  dots.joined(separator: " ") + " Listening…"
        output.write(str, newline: false)
    }
}

struct Prompt {
    var str: String
    var voice: Bool = true
    func render(time: TimeInterval, output: inout Output) {
        let line = TAttributedString(stringLiteral: String(repeating: "┄", count: output.size.width))
            .foregroundColor(.gray)
        output.write(line)
        output.write(("> " as TAttributedString).foregroundColor(.gray), newline: false)
        if voice {
            VoiceAnimation()
                .render(time: time, output: &output)
        }
        output.write(str + "▊", newline: false)
        output.write("") // newline
        output.write(line)
    }
}

let logo = #"""
 __   ___  ___            __       ____  ____   ________     
|/"| /  ")|"  |          /""\     ("  _||_ " | /"       )    
(: |/   / ||  |         /    \    |   (  ) : |(:   \___/     
|    __/  |:  |        /' /\  \   (:  |  | . ) \___  \       
(// _  \   \  |___    //  __'  \   \\ \__/ //   __/  \\      
|: | \  \ ( \_|:  \  /   /  \\  \  /\\ __ //\  /" \   :)     
(__|  \__) \_______)(___/    \___)(__________)(_______/      
                                                             
        __   ___   ______    ________    _______                    
       |/"| /  ") /    " \  |"      "\  /"     "|                   
       (: |/   / // ____  \ (.  ___  :)(: ______)                   
       |    __/ /  /    ) :)|: \   ) || \/    |                     
       (// _  \(: (____/ // (| (___\ || // ___)_
       |: | \  \\        /  |:       :)(:      "|                   
       (__|  \__)\"_____/   (________/  \_______)        
"""#

struct App {
    var steps: [any Step] // unmodified steps
    var remainingSteps: [any Step]
    var stepIndex: Int = 0
    init(steps: [any Step] = sampleSteps) {
        remainingSteps = steps
        self.steps = steps
    }
    var currentStep: (any Step)? {
        get {
            stepIndex < remainingSteps.count ? remainingSteps[stepIndex] : nil
        }
        set {
            if let newValue {
                remainingSteps[stepIndex] = newValue
            }
        }
    }

    mutating func onAppear(context ctx: inout Context) {
        currentStep?.onStart(context: &ctx)
    }

    func logTranscript() {
        var remainder = remainingSteps
        var ctx = Context(appState: .init(), output: .init(size: .zero))
        ctx.output.useEscapeCodes = false
        while !remainder.isEmpty {
            var step = remainder.removeFirst()
            step.onStart(context: &ctx)
            step.onDone(context: &ctx)
        }
        let transcript = ctx.output.scrollFlushable.joined(separator: "\n")
        let url = URL.currentDirectory().appendingPathComponent("transcript", conformingTo: .plainText)
        try! transcript.write(to: url, atomically: true, encoding: .utf8)
    }

    mutating func goBackOneStep() {
        guard stepIndex > 0 else { return }
        stepIndex -= 1
        remainingSteps[stepIndex] = steps[stepIndex]
    }

    mutating func render(time: TimeInterval, context: inout Context) {
        if currentStep != nil {
            currentStep!.render(time: time, context: &context)
            if currentStep!.done {
                currentStep?.onDone(context: &context)
                stepIndex += 1
                currentStep?.onStart(context: &context)
            }
        }
        Prompt(str: context.appState.prompt, voice: context.appState.dictation)
            .render(time: time, output: &context.output)
//        context.output.write("\(time.formatted(.number.precision(.fractionLength(1)))) - \(stepIndex)")
        var statusLine: [TAttributedString] = [
//            TAttributedString("\(stepIndex)")
        ]
        if !context.appState.status.isEmpty {
            statusLine.append(TAttributedString(context.appState.status).foregroundColor(.gray))
        }
        context.output.write(statusLine.joined(separator: " | "))
//        context.output.restoreCursorPosition()
    }

    mutating func interpret(key: Key, context: inout Context) {
        if currentStep != nil {
            if currentStep!.handleKeyPress(key, context: &context) == .handled {
                return
            }
        }
//        output.flushable.append("\(key)")
        switch key {
        case .character("P"):
            goBackOneStep()
         // Prompt interpretation
            /*
        case .character(let c):
            switch c {
            case "\n":
                let att = TAttributedString(stringLiteral: "> \(context.appState.prompt)")
                    .background(color: .init(white: 0.2))
                context.output.flushLine(att)
                context.output.flushLine("")
                context.output.flushLine("⏺ Hello! What can I help you with today?")
                context.output.flushLine("")
                context.appState.prompt = ""
                context.appState.dictation = false
            case "v":
                context.appState.dictation.toggle()
            case "\u{7f}": // backspace
                guard !context.appState.prompt.isEmpty else { return }
                context.appState.prompt.removeLast()
            default:
                context.appState.prompt.append(c)
            }
//        case .left:
//            indent = max(indent - 1, 0)
//        case .right:
//            indent += 1
             */
        case .escape:
            exit(0)
        default:
            ()
        }
    }
}

