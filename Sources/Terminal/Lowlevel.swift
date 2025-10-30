import Darwin
import Foundation


// Taken from https://stackoverflow.com/questions/49748507/listening-to-stdin-in-swift
func enableRawMode(file: Int32) -> termios {
    var raw: termios = .init()
    tcgetattr(file, &raw)
    let original = raw
    raw.c_lflag &= ~(UInt(ECHO | ICANON))
    tcsetattr(file, TCSAFLUSH, &raw);
    return original
}

func setBlocking(_ value: Bool) {
    var flags = fcntl(STDIN_FILENO, F_GETFL, 0)
    flags = value ? flags & ~O_NONBLOCK : flags | O_NONBLOCK
    _ = fcntl(STDIN_FILENO, F_SETFL, flags)
}

func getCharNonBlocking() -> Character? {
    var char: UInt8 = 0
    let result = read(STDIN_FILENO, &char, 1)
    return result == 0 ? nil : Character(.init(char))
}


func _clearScreen() {
    _write("\u{1b}[2J")
}

func move(to: Point) {
    _write("\u{1b}[\(to.y+1);\(to.x+1)H")
}

func moveUp(count: Int = 1) {
    _write("\u{1b}[\(count > 1 ? "\(count)" : "")A")
}

func showCursor(visible: Bool) {
    if visible {
        _write("\u{1b}[?25h")
    } else {
        _write("\u{1b}[?25l")
    }
}

func moveRight(count: Int = 1) {
    _write("\u{1b}[\(count > 1 ? "\(count)" : "")C")
}

func moveToStartOfLine() {
    _write("\u{1b}[F")
}

func moveDown(count: Int = 1) {
    guard count > 0 else { return }
    _write("\u{1b}[\(count > 1 ? "\(count)" : "")B")
}

func moveToBottom() {
    _write("\u{1b}[9999;0H")
}

func _resetFontAndColors() {
    _write("\u{1b}[0m")
}

func getCursorPosition() -> Point? {
    setBlocking(true)
    defer {
        setBlocking(false)
    }
    _write("\u{1b}[6n")

    var buffer: [UInt8] = Array(repeating: 0, count: 32)
    let readCount = read(STDOUT_FILENO, &buffer, buffer.count)
    guard readCount > 0 else {
        return nil
    }
    let cleaned = String(decoding: buffer.prefix(readCount), as: UTF8.self)
        .replacingOccurrences(of: "\u{1b}[", with: "")
        .replacingOccurrences(of: "R", with: "")

    let parts = cleaned.split(separator: ";")
    guard parts.count == 2,
          let row = Int(parts[0]),
          let col = Int(parts[1]) else {
        return nil
    }
    return Point(x: col, y: row)
}

func eraseLine() {
    _write("\u{1b}[2K")
}

func clearScreenFromCursor() {
    _write("\u{1b}[J")
}

func moveToBeginningOfLine() {
    _write("\r")
}

func _storeCursorPosition() {
    _write("\u{1b}[?25l")
}

func _restoreCursorPosition() {
    _write("\u{1b}[?25h")
}

func showCursor() {
    _write("\u{1b}[?25h")
}

//func setColor(foregroundColor: Color?, backgroundColor: Color?) {
//    _write("\u{1b}[0m") // todo this is unnecessarily expensive
//    if let f = foregroundColor {
//        _write("\u{1b}[\(f.foreground)m")
//    } else {
//    }
//    if let b = backgroundColor {
//        _write("\u{1b}[\(b.background)m")
//    }
//}
//
func _write(_ str: String, fd: Int32 = STDOUT_FILENO) {
    fflush(stdout)  // Flush any buffered print() output first
    _ = str.withCString { str in
        write(fd, str, strlen(str))
    }
    fflush(stdout)  // Ensure write is visible before next print()
}

func winsz_handler(sig: Int32) {
//    render(char: nil)
    globalWindowSize = windowSize()
}

nonisolated(unsafe) var globalWindowSize: Size? = nil

/*
var current: ((Int32?) -> Renderable)? = nil

public func render(char: Int32?) {
    var w: winsize = .init()
    _ = ioctl(STDOUT_FILENO, TIOCGWINSZ, &w)
    let size: Size = Size(width: Int(w.ws_col), height: Int(w.ws_row))
    clearScreen()
    move(to: Point(x: 1, y: 1))
    let implicit = current!(char)
    let s = implicit.size(for: ProposedSize(size))
    implicit.render(context: TTYRenderingContext(), size: s)

}

public func run<V: View>(_ rootView: @escaping (Int32?) -> V) {
    current = { c in rootView(c).frame(maxWidth: .max, maxHeight: .max).anyRenderable }
    _ = enableRawMode(file: STDOUT_FILENO)
    render(char: nil)
    signal(SIGWINCH, winsz_handler)
    _ = enableRawMode(file: STDIN_FILENO)
    var c = getchar()
    while true {
        render(char: c)
        c = getchar()
    }
}

*/

func windowSize() -> Size {
    var w: winsize = .init()
    _ = ioctl(STDOUT_FILENO, TIOCGWINSZ, &w)
    return Size(width: Int(w.ws_col), height: Int(w.ws_row))
}


@MainActor
public func run() {
    _ = enableRawMode(file: STDOUT_FILENO)
    signal(SIGWINCH, winsz_handler)
    let startTime = Date.now
    globalWindowSize = windowSize()
    print(logo.flagFill().render())
    print("\n\n")

    setBlocking(false)
    showCursor(visible: false)
    var app = App()
    var ctx = Context(appState: .init(), output: Output(size: globalWindowSize!))
    app.onAppear(context: &ctx)
    ctx.output.flushEverything()
    ctx.output.clearAndFlush()
    app.render(time: 0, context: &ctx)
    app.logTranscript()
    ctx.output.flushEverything()

    var frameCounter = 0
    while true {
        let size = globalWindowSize!
        if size != ctx.output.size {
            ctx.output.size = size
            ctx.output.clearScreen()
        }
        if let key = readKey() {
            app.interpret(key: key, context: &ctx)
        }

        let time = Date.now.timeIntervalSince(startTime)

        ctx.output.clearAndFlush()
        app.render(time: time, context: &ctx)
        ctx.output.flushEverything()
//        ctx.output.write("\(globalWindowSize!)")
//        exit(0)
        usleep(50_000) 
//        ctx.output.write("Frame \(frameCounter)")
        frameCounter += 1
    }
    ctx.output.reset()
}
