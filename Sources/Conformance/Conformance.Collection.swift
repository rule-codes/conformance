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

        var indices = values.indices.makeIterator()
        var end = values.startIndex
        for (position, expected) in contents.enumerated() {
            if end == values.endIndex { return .init("endIndex is at \(position), not \(contents.count)") }
            if !(end < values.endIndex) { return .init("the index at \(position) < endIndex is false") }
            let element = values[end]
            if element != expected { return .init("the element at \(position) is \(element), not \(expected)") }
            let next = values.index(after: end)
            if !(end < next) { return .init("index(after:) does not ascend at \(position)") }
            if indices.next() != end { return .init("indices differ from repeated index(after:)") }
            end = next
        }
        if end != values.endIndex { return .init("endIndex is not at \(contents.count)") }
        if indices.next() != nil { return .init("indices differ from repeated index(after:)") }

        var start = values.startIndex
        for i in 0...contents.count {
            var end = start
            for j in i...contents.count {
                guard start <= end else { return .init("the index at \(i) <= the index at \(j) is false") }
                if values.index(start, offsetBy: j - i) != end {
                    return .init("index(_:offsetBy:) from \(i) by \(j - i) differs from repeated index(after:)")
                }
                let distance = values.distance(from: start, to: end)
                if distance != j - i { return .init("distance(from:to:) from \(i) to \(j) is \(distance)") }
                let slice = values[start..<end]
                if !slice.elementsEqual(contents[..<j].dropFirst(i)) {
                    var elements: [Values.Element] = []
                    for element in slice { elements.append(element) }
                    return .init("the slice from \(i) to \(j) is \(elements)")
                }
                if end < values.endIndex { end = values.index(after: end) }
            }
            if start < values.endIndex { start = values.index(after: start) }
        }
        return nil
    }
}
