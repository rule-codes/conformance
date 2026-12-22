import Conformance
import Testing

@Suite struct `Conformance.Sequence Tests` {
    @Test func `an element that is not the expected one is named`() {
        #expect(violation([1, 3])?.description == "next() is 3 at 1, not 2")
    }

    @Test func `a sequence that ends early is named`() {
        #expect(violation([1])?.description == "next() is nil at 1, not 2")
    }

    @Test func `a sequence that goes on is named`() {
        #expect(violation([1, 2, 3])?.description == "next() is 3 at 2, not nil")
    }

    @Test func `an iterator that goes on after nil is named`() {
        #expect(violation([1, 2, nil, 3])?.description == "next() is 3 after nil")
    }

    @Test func `an underestimatedCount over the count is named`() {
        #expect(violation([1, 2], underestimatedCount: 3)?.description == "underestimatedCount is 3 for 2 elements")
    }

    @Test func `a sequence that keeps the laws has no violation`() {
        #expect(violation([1, 2], underestimatedCount: 2) == nil)
        #expect(Conformance.Sequence.violation(of: Script(answers: [], underestimatedCount: 0), contents: []) == nil)
    }

    private func violation(_ answers: [Int?], underestimatedCount: Int = 0) -> Conformance.Violation? {
        Conformance.Sequence.violation(
            of: Script(answers: answers, underestimatedCount: underestimatedCount),
            contents: [1, 2]
        )
    }
}

private struct Script: Swift.Sequence, IteratorProtocol {
    var answers: [Int?]
    let underestimatedCount: Int

    mutating func next() -> Int? { answers.isEmpty ? nil : answers.removeFirst() }
}
