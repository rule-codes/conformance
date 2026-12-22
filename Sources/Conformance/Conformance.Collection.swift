extension Conformance {
    public enum Collection {}
}

extension Conformance.Collection {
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

        var indices = [values.startIndex]
        for (position, expected) in contents.enumerated() {
            let index = indices[position]
            if index == values.endIndex { return .init("endIndex is at \(position), not \(contents.count)") }
            if values[index] != expected { return .init("the element at \(position) is \(values[index]), not \(expected)") }
            let next = values.index(after: index)
            if !(index < next) { return .init("index(after:) does not ascend at \(position)") }
            indices.append(next)
        }
        if indices[contents.count] != values.endIndex { return .init("endIndex is not at \(contents.count)") }
        if !values.indices.elementsEqual(indices.dropLast()) { return .init("indices differ from repeated index(after:)") }

        for (i, start) in indices.enumerated() {
            for (j, end) in indices.enumerated() where i <= j {
                if values.index(start, offsetBy: j - i) != end {
                    return .init("index(_:offsetBy:) from \(i) by \(j - i) differs from repeated index(after:)")
                }
                let distance = values.distance(from: start, to: end)
                if distance != j - i { return .init("distance(from:to:) from \(i) to \(j) is \(distance)") }
                let slice = Array(values[start..<end])
                if slice != Array(contents[i..<j]) { return .init("the slice from \(i) to \(j) is \(slice)") }
            }
        }
        return nil
    }
}
