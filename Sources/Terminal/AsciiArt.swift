extension String {
    func flagFill() -> TAttributedString {
        let lines = split(separator: "\n", omittingEmptySubsequences: false)
        let width = lines.map { $0.count }.max() ?? 0
        let result: [TAttributedString] = lines.map { line in
            let p0 = line.prefix(width/3)
            let p1 = line.dropFirst(width/3).prefix(width/3)
            let p2 = line.dropFirst(2*(width/3)).prefix(width/3)
            return TAttributedString(stringLiteral: String(p0))
                .foregroundColor(.green)
            + TAttributedString(stringLiteral: String(p1))
                .foregroundColor(.white)
            + TAttributedString(stringLiteral: String(p2))
                .foregroundColor(.red)
        }

        return result.dropFirst().reduce(result[0], { $0 + "\n" + $1 })
    }
}
