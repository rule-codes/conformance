extension Conformance {
    public enum Hashing {}
}

extension Conformance.Hashing {
    public static func violation<Value: Hashable>(groups: [[Value]]) -> Conformance.Violation? {
        if let violation = Conformance.Equality.violation(groups: groups) { return violation }
        for (i, left) in groups.enumerated() {
            for (j, right) in groups.enumerated() {
                for a in left {
                    for b in right {
                        if i == j, hashes(of: a) != hashes(of: b) {
                            return .init("\(a) == \(b) is true and their hashes differ")
                        }
                        if i != j, hashes(of: a) == hashes(of: b) {
                            return .init("\(a) == \(b) is false and their hashes are equal for every seed")
                        }
                    }
                }
            }
        }
        return nil
    }

    private static func hashes<Value: Hashable>(of value: Value) -> [Int] {
        (0..<4).map { seed in
            var hasher = Hasher()
            hasher.combine(seed)
            value.hash(into: &hasher)
            return hasher.finalize()
        }
    }
}
