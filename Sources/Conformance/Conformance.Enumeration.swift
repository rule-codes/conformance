extension Conformance {
    public enum Enumeration {}
}

extension Conformance.Enumeration {
    @inlinable
    public static func violation<Value: CaseIterable & Equatable>(contents: [Value]) -> Conformance.Violation? {
        let cases = Value.allCases
        for (position, value) in cases.enumerated() where cases.prefix(position).contains(value) {
            return .init("\(value) is in allCases more than once")
        }
        if cases.count != contents.count { return .init("allCases has \(cases.count) values, not \(contents.count)") }
        for (value, expected) in zip(cases, contents) where value != expected {
            return .init("allCases has \(value) in the place of \(expected)")
        }
        return nil
    }
}
