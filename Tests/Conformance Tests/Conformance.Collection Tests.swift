import Conformance
import Testing

@Suite struct `Conformance.Collection Tests` {
    @Test(arguments: [
        (Law.sequence, "next() is 0 at 0, not 1"),
        (.passes, "in a second pass, next() is nil at 0, not 1"),
        (.count, "count is 4, not 3"),
        (.empty, "isEmpty is true for 3 elements"),
        (.early, "endIndex is at 2, not 3"),
        (.late, "endIndex is not at 3"),
        (.element, "the element at 0 is 0, not 1"),
        (.ascent, "index(after:) does not ascend at 0"),
        (.indices, "indices differ from repeated index(after:)"),
        (.surplus, "indices differ from repeated index(after:)"),
        (.offset, "index(_:offsetBy:) from 0 by 0 differs from repeated index(after:)"),
        (.distance, "distance(from:to:) from 0 to 0 is 1"),
        (.slice, "the slice from 0 to 1 is []"),
    ])
    fileprivate func `a collection that breaks one law is named`(broken: Law, violation: String) {
        #expect(Conformance.Collection.violation(of: Flawed(broken: broken), contents: [1, 2, 3])?.description == violation)
    }

    @Test(arguments: [
        (Disorder.end, "the index at 0 < endIndex is false"),
        (.reflexive, "the index at 0 <= the index at 0 is false"),
    ])
    fileprivate func `an index whose order breaks a law is named`(disorder: Disorder, violation: String) {
        #expect(Conformance.Collection.violation(of: Disordered(disorder: disorder), contents: [1, 2, 3])?.description == violation)
    }

    @Test func `a slice that breaks its laws and miscounts itself is named by what it gives`() {
        #expect(
            Conformance.Collection.violation(of: Miscounted(bounds: 0..<2, isSlice: false), contents: [1, 2])?.description
                == "the slice from 0 to 0 is [0]"
        )
    }

    @Test func `a collection that keeps the laws has no violation`() {
        #expect(Conformance.Collection.violation(of: Flawed(broken: nil), contents: [1, 2, 3]) == nil)
        #expect(Conformance.Collection.violation(of: "né", contents: ["n", "é"]) == nil)
        #expect(Conformance.Collection.violation(of: [Int](), contents: []) == nil)
    }
}

private enum Law {
    case sequence, passes, count, empty, early, late, element, ascent, indices, surplus, offset, distance, slice
}

private final class Passes {
    var count = 0
}

private struct Flawed: Swift.Collection {
    let broken: Law?
    let passes = Passes()
    let values = [1, 2, 3]

    var startIndex: Int { 0 }
    var endIndex: Int {
        switch broken {
        case .early: 2
        case .late: 4
        default: 3
        }
    }
    var count: Int { broken == .count ? 4 : 3 }
    var underestimatedCount: Int { 0 }
    var isEmpty: Bool { broken == .empty }
    var indices: Range<Int> {
        switch broken {
        case .indices: 0..<2
        case .surplus: 0..<4
        default: 0..<3
        }
    }

    subscript(position: Int) -> Int { broken == .element ? 0 : values[position] }

    subscript(bounds: Range<Int>) -> ArraySlice<Int> {
        broken == .slice ? values[bounds].dropLast() : values[bounds]
    }

    func index(after index: Int) -> Int { broken == .ascent ? index : index + 1 }

    func index(_ index: Int, offsetBy distance: Int) -> Int { index + distance + (broken == .offset ? 1 : 0) }

    func distance(from start: Int, to end: Int) -> Int { end - start + (broken == .distance ? 1 : 0) }

    func makeIterator() -> IndexingIterator<[Int]> {
        passes.count += 1
        return switch broken {
        case .sequence: [0].makeIterator()
        case .passes where passes.count > 1: [].makeIterator()
        default: values.makeIterator()
        }
    }
}

private enum Disorder {
    case end, reflexive
}

private struct Disordered: Swift.Collection {
    struct Index: Comparable {
        let value: Int
        let disorder: Disorder

        static func < (left: Self, right: Self) -> Bool {
            switch left.disorder {
            case .end: left.value < right.value && right.value < 3
            case .reflexive: left.value <= right.value
            }
        }
    }

    let disorder: Disorder

    var startIndex: Index { Index(value: 0, disorder: disorder) }
    var endIndex: Index { Index(value: 3, disorder: disorder) }
    var count: Int { 3 }

    subscript(position: Index) -> Int { position.value + 1 }

    func index(after index: Index) -> Index { Index(value: index.value + 1, disorder: disorder) }
}

private struct Miscounted: Swift.Collection {
    let bounds: Range<Int>
    let isSlice: Bool

    var startIndex: Int { bounds.lowerBound }
    var endIndex: Int { bounds.upperBound }
    var count: Int { isSlice ? 2 : bounds.count }

    subscript(position: Int) -> Int { position + 1 }

    subscript(bounds: Range<Int>) -> Miscounted { Miscounted(bounds: bounds, isSlice: true) }

    func index(after index: Int) -> Int { index + 1 }

    func makeIterator() -> IndexingIterator<[Int]> { (isSlice ? [0] : [1, 2]).makeIterator() }
}
