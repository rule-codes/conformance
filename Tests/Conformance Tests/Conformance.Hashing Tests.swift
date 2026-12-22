import Conformance
import Testing

@Suite struct `Conformance.Hashing Tests` {
    @Test func `an equality that is always true is named`() {
        #expect(Conformance.Hashing.violation(groups: [[Always.one], [.two]])?.description == "one == two is true")
    }

    @Test func `equal values with different hashes are named`() {
        #expect(
            Conformance.Hashing.violation(groups: [[Split(name: "a", note: 1), Split(name: "a", note: 2)]])?.description
                == "a1 == a2 is true and their hashes differ"
        )
    }

    @Test func `a hash that leaves out what tells two values apart is named`() {
        #expect(
            Conformance.Hashing.violation(groups: [[Constant.one], [.two]])?.description
                == "one == two is false and their hashes are equal for every seed"
        )
    }

    @Test func `a hash that keeps the laws has no violation`() {
        #expect(Conformance.Hashing.violation(groups: [["a", "a"], ["b"], [""]]) == nil)
    }
}

private enum Always: Hashable {
    case one, two

    static func == (left: Self, right: Self) -> Bool { true }
}

private struct Split: Hashable, CustomStringConvertible {
    let name: String
    let note: Int

    var description: String { "\(name)\(note)" }

    static func == (left: Self, right: Self) -> Bool { left.name == right.name }

    func hash(into hasher: inout Hasher) {
        hasher.combine(name)
        hasher.combine(note)
    }
}

private enum Constant: Hashable {
    case one, two

    func hash(into hasher: inout Hasher) {}
}
