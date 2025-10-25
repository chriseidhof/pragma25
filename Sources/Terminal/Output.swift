import Darwin

struct OldCursorPosition: Equatable, CustomStringConvertible {
    var linesWritten: Int = 0
    var column: Int = 0

    var description: String {
        "(lw: \(linesWritten), col: \(column))"
    }
}

// We distinguish between two kinds of output. Scrollable "persistent" output and interactive output.

struct Output {
    var linesWritten: [String] = []
//    var offset: Int = 0 // how many lines we've moved up
    var size: Size
    var oldCursorPosition: OldCursorPosition? = nil
    var scrollFlushable: [String] = []
    var flushable: [String] = []
    var currentState: Attributes = .init()
    var useEscapeCodes: Bool = true

    var fd: UnsafeMutablePointer<FILE>!

    init(size: Size) {
        fd = fopen("log.txt", "w")
        self.size = size
    }

    mutating func writePersistent(_ string: String) {
        scrollFlushable.append(string)
    }

    mutating func writePersistent(_ string: TAttributedString) {
//        if linesWritten.count == 0 {
//            print(string.render())
//        } else {
        if useEscapeCodes {
            scrollFlushable.append(string.render())
        } else {
            scrollFlushable.append(string.plainText())
        }
//        }
    }

    var _cachedLinesWritten: [String] = []

    mutating func clearAndFlush() {
        log("Erasing \(linesWritten.count) lines")
        moveUp(count: linesWritten.count)
        clearScreenFromCursor()
        linesWritten = []
        oldCursorPosition = nil
        resetColors()
        flushFlushables()
        _resetFontAndColors()
    }

    mutating func resetColors() {
        _resetFontAndColors()
        currentState = .init()

    }

    mutating func afterClear() {

    }

    mutating func flushFlushables() {
        for f in scrollFlushable {
            print(f)
        }
        scrollFlushable.removeAll()
    }

    mutating func up(count: Int = 1) {
        return
        /*
        guard count > 0 else { return }
        moveUp(count: count)
        offset += count
         */
    }

    mutating func reset() {
//        moveDown(count: offset)
        showCursor(visible: true)
    }

    mutating func storeCursorPosition(x: Int) {
        return
        let column = x
        oldCursorPosition = .init(linesWritten: linesWritten.count, column: column)
    }

    mutating func log(_ string: String) {
        // append to file in `fd`
        if let fd = fd {
            fputs(string, fd)
            fputs("\n", fd) // Add newline for each log entry
            fflush(fd) // Ensure data is written to disk immediately
        }
    }

    mutating func closeLogFile() {
        if let fd = fd {
            fclose(fd)
            self.fd = nil
        }
    }

    mutating func restoreCursorPosition() {
        return
        /*
        log("\(oldCursorPosition) -- offset: \(offset), linesWritten: \(linesWritten.count)")

        guard let old = oldCursorPosition else { return }
        assert(offset == 0)
//        write("restore \(offset) \(linesWritten)-\(old.linesWritten)")
        up(count: linesWritten.count-old.linesWritten)
        moveToStartOfLine()
        moveDown()
        moveRight(count: old.column-1)
         */

    }

    mutating func write(_ string: String, newline: Bool = true, resetColors: Bool = true) {

        if linesWritten.isEmpty {
            linesWritten = [""]
        }

        if resetColors {
            linesWritten[linesWritten.endIndex-1] += "\u{001B}[0m"
            currentState = .init()
        }

        let lines = string.split(separator: "\n", omittingEmptySubsequences: false).map { String($0) }
        guard !lines.isEmpty else { return }

        linesWritten[linesWritten.endIndex-1] += lines[0]
        linesWritten.append(contentsOf: lines.dropFirst())
        if newline {
            linesWritten.append("")
        }

        /*
        if newline {
            linesWritten.append(contentsOf: lines)
        } else {
            assert(lines.count == 1) // todo
            if linesWritten.isEmpty {
                linesWritten = [""]
            }
            linesWritten[linesWritten.endIndex-1].append(string)
        }
         */
//        print(string, terminator: newline ? "\n" : "")
    }

    mutating func flushEverything() {
        for l in linesWritten {
            print(l)
        }
    }

    mutating func write(_ attString: TAttributedString, newline: Bool = true) {
        write(attString.renderStateful(state: &currentState), newline: newline, resetColors: false)
    }
}
