import Conformance
import Testing

@Suite struct `Conformance.Enumeration Tests` {
    @Test func `a value that is there twice is named`() {
        #expect(Conformance.Enumeration.violation(contents: [Twice.one, .two])?.description == "one is in allCases more than once")
    }

    @Test func `a value that is left out is named`() {
        #expect(Conformance.Enumeration.violation(contents: [Short.one, .two])?.description == "allCases has 1 values, not 2")
    }

    @Test func `a value in the place of another is named`() {
        #expect(
            Conformance.Enumeration.violation(contents: [Turned.one, .two])?.description == "allCases has two in the place of one"
        )
    }

    @Test func `an enumeration that keeps the laws has no violation`() {
        #expect(Conformance.Enumeration.violation(contents: [Side.left, .right]) == nil)
    }
}

private enum Twice: CaseIterable {
    case one, two

    static var allCases: [Self] { [.one, .two, .one] }
}

private enum Short: CaseIterable {
    case one, two

    static var allCases: [Self] { [.one] }
}

private enum Turned: CaseIterable {
    case one, two

    static var allCases: [Self] { [.two, .one] }
}

private enum Side: CaseIterable {
    case left, right
}
