import Darwin

enum Key: Hashable {
    case character(Character)
    case up, down, left, right
    case tab
    case shiftTab
    case escape
    case unknown
}

func readKey() -> Key? {
    guard let first = getCharNonBlocking() else {
        return nil
    }
    guard first != "\0" else { return nil }

    if first.asciiValue == 9 {
        return .tab
    }

    // Check for escape sequences
    if first.asciiValue == 27 {
        // Try to read the next character
        usleep(1000) // Small delay to let the sequence arrive

        guard let second = getCharNonBlocking(), second == "[" else {
            return .escape // Just ESC key pressed
        }

        guard let third = getCharNonBlocking() else {
            return .unknown
        }

        // Parse arrow keys
        switch third {
        case "A": return .up
        case "B": return .down
        case "C": return .right
        case "D": return .left
        case "Z": return .shiftTab
        default: return .unknown
        }
    }

    return .character(first)
}
