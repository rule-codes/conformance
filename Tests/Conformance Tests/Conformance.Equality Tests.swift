import Conformance
import Testing

@Suite struct `Conformance.Equality Tests` {
    @Test func `an equality that holds one way round only is named`() {
        #expect(Conformance.Equality.violation(groups: [[OneWay.left], [.right]])?.description == "right == left is true")
    }

    @Test func `an equality that is always true is named`() {
        #expect(Conformance.Equality.violation(groups: [[Always.one], [.two]])?.description == "one == two is true")
    }

    @Test func `an equality that keeps the laws has no violation`() {
        #expect(Conformance.Equality.violation(groups: [[1, 1], [2]]) == nil)
    }
}

private enum OneWay: Equatable {
    case left, right

    static func == (left: Self, right: Self) -> Bool {
        switch (left, right) {
        case (.left, .right): false
        default: true
        }
    }
}

private enum Always: Equatable {
    case one, two

    static func == (left: Self, right: Self) -> Bool { true }
}
