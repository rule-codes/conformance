extension Conformance {
    public enum Order {}
}

extension Conformance.Order {
    @inlinable
    public static func violation<Value: Comparable>(ascending values: [Value]) -> Conformance.Violation? {
        for (i, a) in values.enumerated() {
            for (j, b) in values.enumerated() {
                if (a < b) != (i < j) { return .init("\(a) < \(b) is \(a < b)") }
                if (a == b) != (i == j) { return .init("\(a) == \(b) is \(a == b)") }
                if (a > b) != (i > j) { return .init("\(a) > \(b) is \(a > b)") }
                if (a <= b) != (i <= j) { return .init("\(a) <= \(b) is \(a <= b)") }
                if (a >= b) != (i >= j) { return .init("\(a) >= \(b) is \(a >= b)") }
            }
        }
        return nil
    }
}
