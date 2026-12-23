extension Conformance {
    public enum Sequence {}
}

extension Conformance.Sequence {
    @inlinable
    public static func violation<Values: Swift.Sequence>(
        of values: Values,
        contents: [Values.Element]
    ) -> Conformance.Violation? where Values.Element: Equatable {
        let underestimated = values.underestimatedCount
        if underestimated > contents.count {
            return .init("underestimatedCount is \(underestimated) for \(contents.count) elements")
        }
        var iterator = values.makeIterator()
        for (position, expected) in contents.enumerated() {
            guard let element = iterator.next() else {
                return .init("next() is nil at \(position), not \(expected)")
            }
            if element != expected { return .init("next() is \(element) at \(position), not \(expected)") }
        }
        if let element = iterator.next() { return .init("next() is \(element) at \(contents.count), not nil") }
        if let element = iterator.next() { return .init("next() is \(element) after nil") }
        return nil
    }
}
