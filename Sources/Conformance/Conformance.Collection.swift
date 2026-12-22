extension Conformance {
    public enum Collection {}
}

extension Conformance.Collection {
    public static func violation<Values: Swift.Collection>(
        of values: Values,
        contents: [Values.Element]
    ) -> String? where Values.Element: Equatable {
        if let violation = Conformance.Sequence.violation(of: values, contents: contents) { return violation }
        if let violation = Conformance.Sequence.violation(of: values, contents: contents) {
            return "in a second pass, \(violation)"
        }
        if values.count != contents.count { return "count is \(values.count), not \(contents.count)" }
        if values.isEmpty != contents.isEmpty { return "isEmpty is \(values.isEmpty) for \(contents.count) elements" }

        var indices = [values.startIndex]
        for (position, expected) in contents.enumerated() {
            let index = indices[position]
            if index == values.endIndex { return "endIndex is at \(position), not \(contents.count)" }
            if values[index] != expected { return "the element at \(position) is \(values[index]), not \(expected)" }
            let next = values.index(after: index)
            if !(index < next) { return "index(after:) does not ascend at \(position)" }
            indices.append(next)
        }
        if indices[contents.count] != values.endIndex { return "endIndex is not at \(contents.count)" }
        if !values.indices.elementsEqual(indices.dropLast()) { return "indices differ from repeated index(after:)" }

        for (i, start) in indices.enumerated() {
            for (j, end) in indices.enumerated() where i <= j {
                if values.index(start, offsetBy: j - i) != end {
                    return "index(_:offsetBy:) from \(i) by \(j - i) differs from repeated index(after:)"
                }
                let distance = values.distance(from: start, to: end)
                if distance != j - i { return "distance(from:to:) from \(i) to \(j) is \(distance)" }
                let slice = Array(values[start..<end])
                if slice != Array(contents[i..<j]) { return "the slice from \(i) to \(j) is \(slice)" }
            }
        }
        return nil
    }
}
