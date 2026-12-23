extension Conformance {
    public enum Collection {}
}

extension Conformance.Collection {
    @inlinable
    public static func violation<Values: Swift.Collection>(
        of values: Values,
        contents: [Values.Element]
    ) -> Conformance.Violation? where Values.Element: Equatable {
        if let violation = Conformance.Sequence.violation(of: values, contents: contents) { return violation }
        if let violation = Conformance.Sequence.violation(of: values, contents: contents) {
            return .init("in a second pass, \(violation)")
        }
        if values.count != contents.count { return .init("count is \(values.count), not \(contents.count)") }
        if values.isEmpty != contents.isEmpty { return .init("isEmpty is \(values.isEmpty) for \(contents.count) elements") }

        var end = values.startIndex
        for (position, expected) in contents.enumerated() {
            if end == values.endIndex { return .init("endIndex is at \(position), not \(contents.count)") }
            if values[end] != expected { return .init("the element at \(position) is \(values[end]), not \(expected)") }
            let next = values.index(after: end)
            if !(end < next) { return .init("index(after:) does not ascend at \(position)") }
            end = next
        }
        if end != values.endIndex { return .init("endIndex is not at \(contents.count)") }

        var indices = values.indices.makeIterator()
        var index = values.startIndex
        for _ in contents.indices {
            if indices.next() != index { return .init("indices differ from repeated index(after:)") }
            index = values.index(after: index)
        }
        if indices.next() != nil { return .init("indices differ from repeated index(after:)") }

        var start = values.startIndex
        for i in 0...contents.count {
            var end = start
            for j in i...contents.count {
                if values.index(start, offsetBy: j - i) != end {
                    return .init("index(_:offsetBy:) from \(i) by \(j - i) differs from repeated index(after:)")
                }
                let distance = values.distance(from: start, to: end)
                if distance != j - i { return .init("distance(from:to:) from \(i) to \(j) is \(distance)") }
                if !values[start..<end].elementsEqual(contents[i..<j]) {
                    return .init("the slice from \(i) to \(j) is \(Array(values[start..<end]))")
                }
                if j < contents.count { end = values.index(after: end) }
            }
            if i < contents.count { start = values.index(after: start) }
        }
        return nil
    }
}
