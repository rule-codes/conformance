extension Conformance {
    public enum Equality {}
}

extension Conformance.Equality {
    @inlinable
    public static func violation<Value: Equatable>(groups: [[Value]]) -> Conformance.Violation? {
        for (i, left) in groups.enumerated() {
            for (j, right) in groups.enumerated() {
                for a in left {
                    for b in right where (a == b) != (i == j) {
                        return .init("\(a) == \(b) is \(a == b)")
                    }
                }
            }
        }
        return nil
    }
}
