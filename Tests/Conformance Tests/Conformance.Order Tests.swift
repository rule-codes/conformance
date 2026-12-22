import Conformance
import Testing

@Suite struct `Conformance.Order Tests` {
    @Test(arguments: [
        (Operator.less, "1 < 1 is true"),
        (.equal, "1 == 2 is true"),
        (.greater, "1 > 1 is true"),
        (.lessOrEqual, "1 <= 1 is false"),
        (.greaterOrEqual, "1 >= 1 is false"),
    ])
    fileprivate func `an operator that disagrees with the order is named`(broken: Operator, violation: String) {
        let values = [Flawed(value: 1, broken: broken), Flawed(value: 2, broken: broken)]
        #expect(Conformance.Order.violation(ascending: values)?.description == violation)
    }

    @Test func `an order that holds one way round only is named`() {
        #expect(Conformance.Order.violation(ascending: [Both.one, .two])?.description == "one > two is true")
    }

    @Test func `an order that keeps the laws has no violation`() {
        #expect(Conformance.Order.violation(ascending: [1, 2, 3]) == nil)
    }
}

private enum Operator {
    case less, equal, greater, lessOrEqual, greaterOrEqual
}

private struct Flawed: Comparable, CustomStringConvertible {
    let value: Int
    let broken: Operator

    var description: String { "\(value)" }

    static func < (left: Self, right: Self) -> Bool {
        left.broken == .less ? left.value <= right.value : left.value < right.value
    }

    static func == (left: Self, right: Self) -> Bool { left.broken == .equal || left.value == right.value }

    static func > (left: Self, right: Self) -> Bool {
        left.broken == .greater ? left.value >= right.value : left.value > right.value
    }

    static func <= (left: Self, right: Self) -> Bool {
        left.broken == .lessOrEqual ? left.value < right.value : left.value <= right.value
    }

    static func >= (left: Self, right: Self) -> Bool {
        left.broken == .greaterOrEqual ? left.value > right.value : left.value >= right.value
    }
}

private enum Both: Comparable {
    case one, two

    static func < (left: Self, right: Self) -> Bool { left != right }
}
