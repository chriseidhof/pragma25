//


public struct Point: Codable, Hashable, Sendable {
    public var x: Int = 0
    public var y: Int = 0
    public init(x: Int = 0, y: Int = 0) {
        self.x = x
        self.y = y
    }

    static public let zero = Point()
}

public struct Rect: Codable, Hashable, Sendable {
    public var origin: Point = .zero
    public var size: Size = .zero
    public init(origin: Point, size: Size) {
        self.origin = origin
        self.size = size
    }
}

extension Rect {
    public var normalized: Rect {
        var result = self
        if result.size.width < 0 {
            result.origin.x += result.size.width
            result.size.width = -result.size.width
        }
        if result.size.height < 0 {
            result.origin.y += result.size.height
            result.size.height = -result.size.height
        }
        return result
    }
}

public struct Size: Codable, Hashable, Sendable {
    public var width: Int = 0
    public var height: Int = 0

    public init(width: Int = 0, height: Int = 0) {
        self.width = width
        self.height = height
    }

    static public let zero = Self()
}

extension Rect {
    public func contains(_ point: Point) -> Bool {
        point.x >= origin.x &&
        point.x < origin.x + size.width &&
        point.y >= origin.y &&
        point.y < origin.y + size.height
    }
}

extension Rect  {
    public var top: Point {
        return .init(x: origin.x + size.width / 2 , y: origin.y)
    }

    public var bottom: Point {
        return .init(x: origin.x + size.width / 2 , y: origin.y + size.height-1)
    }
}
