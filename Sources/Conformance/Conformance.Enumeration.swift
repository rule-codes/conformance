extension Conformance {
    public enum Enumeration {}
}

extension Conformance.Enumeration {
    public static func violation<Value: CaseIterable & Equatable>(contents: [Value]) -> String? {
        let cases = Array(Value.allCases)
        for (position, value) in cases.enumerated() where cases[..<position].contains(value) {
            return "\(value) is in allCases more than once"
        }
        if cases.count != contents.count { return "allCases has \(cases.count) values, not \(contents.count)" }
        for (value, expected) in zip(cases, contents) where value != expected {
            return "allCases has \(value) in the place of \(expected)"
        }
        return nil
    }
}
