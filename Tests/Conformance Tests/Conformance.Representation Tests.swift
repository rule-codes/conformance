import Conformance
import Testing

@Suite struct `Conformance.Representation Tests` {
    @Test func `a raw value that is not the known one is named`() {
        #expect(
            Conformance.Representation.violation(pairs: [(Level.low, 2)], refused: [])?.description
                == "the raw value of low is 1, not 2"
        )
    }

    @Test func `a known raw value that is refused is named`() {
        #expect(Conformance.Representation.violation(pairs: [(Closed(), 1)], refused: [])?.description == "1 is refused, not closed")
    }

    @Test func `a raw value that gives another value is named`() {
        #expect(Conformance.Representation.violation(pairs: [(Swapped.one, 1)], refused: [])?.description == "1 gives two, not one")
    }

    @Test func `a raw value that ought to be refused is named`() {
        #expect(
            Conformance.Representation.violation(pairs: [(Level.low, 1)], refused: [3, 2])?.description
                == "2 gives high and is not refused"
        )
    }

    @Test func `a representation that keeps the laws has no violation`() {
        #expect(Conformance.Representation.violation(pairs: [(Level.low, 1), (.high, 2)], refused: [0, 3]) == nil)
    }
}

private enum Level: Int {
    case low = 1
    case high
}

private struct Closed: RawRepresentable, Equatable, CustomStringConvertible {
    var rawValue: Int { 1 }
    var description: String { "closed" }

    init() {}

    init?(rawValue: Int) { nil }
}

private enum Swapped: RawRepresentable {
    case one, two

    var rawValue: Int { self == .one ? 1 : 2 }

    init?(rawValue: Int) { self = rawValue == 1 ? .two : .one }

    static func == (left: Self, right: Self) -> Bool {
        switch (left, right) {
        case (.one, .one), (.two, .two): true
        default: false
        }
    }
}
