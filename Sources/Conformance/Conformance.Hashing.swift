extension Conformance {
    public enum Hashing {}
}

extension Conformance.Hashing {
    @inlinable
    public static func violation<Value: Hashable>(groups: [[Value]]) -> Conformance.Violation? {
        if let violation = Conformance.Equality.violation(groups: groups) { return violation }
        for (i, left) in groups.enumerated() {
            for (j, right) in groups.enumerated() {
                for a in left {
                    for b in right {
                        let alike = seeds.allSatisfy { hash(of: a, seed: $0) == hash(of: b, seed: $0) }
                        if i == j, !alike { return .init("\(a) == \(b) is true and their hashes differ") }
                        if i != j, alike { return .init("\(a) == \(b) is false and their hashes are equal for every seed") }
                    }
                }
            }
        }
        return nil
    }

    @inlinable
    static var seeds: Range<Int> { 0..<4 }

    @inlinable
    static func hash<Value: Hashable>(of value: Value, seed: Int) -> Int {
        var hasher = Hasher()
        hasher.combine(seed)
        value.hash(into: &hasher)
        return hasher.finalize()
    }
}
