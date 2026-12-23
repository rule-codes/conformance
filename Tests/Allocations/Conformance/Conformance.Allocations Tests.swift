#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Conformance
    import Testing

    private enum Side: Int, CaseIterable {
        case left, right

        static let allCases: [Side] = [.left, .right]
    }

    private enum Refusal: Swift.Error {
        case refused
    }

    private let pairs: [(value: Int, text: String)] = [(value: 1, text: "1")]
    private let refused: [String] = ["a"]
    private let elements: [Int] = [1, 2, 3]
    private let groups: [[Int]] = [[1, 1], [2]]
    private let sides: [Side] = [.left, .right]
    private let raws: [(value: Side, raw: Int)] = [(value: .left, raw: 0), (value: .right, raw: 1)]
    private let unknown: [Int] = [2]

    extension Allocations {
        @Test
        func `a coding that keeps the laws is checked without allocating`() {
            Self.record("Conformance.Coding.violation(pairs:refused:encode:decode:)", expected: 0) {
                Benchmark.consume(
                    Conformance.Coding.violation(
                        pairs: pairs,
                        refused: refused,
                        encode: { (_: Int) throws(Refusal) -> String in "1" },
                        decode: { (text: String) throws(Refusal) -> Int in
                            if text == "1" { return 1 }
                            throw Refusal.refused
                        }
                    )
                )
            }
        }

        @Test
        func `a collection that keeps the laws is checked without allocating`() {
            Self.record("Conformance.Collection.violation(of:contents:)", expected: 0) {
                Benchmark.consume(Conformance.Collection.violation(of: elements, contents: elements))
            }
        }

        @Test
        func `an enumeration that keeps the laws is checked without allocating`() {
            Self.record("Conformance.Enumeration.violation(contents:)", expected: 0) {
                Benchmark.consume(Conformance.Enumeration.violation(contents: sides))
            }
        }

        @Test
        func `an equality that keeps the laws is checked without allocating`() {
            Self.record("Conformance.Equality.violation(groups:)", expected: 0) {
                Benchmark.consume(Conformance.Equality.violation(groups: groups))
            }
        }

        @Test
        func `a hashing that keeps the laws is checked without allocating`() {
            Self.record("Conformance.Hashing.violation(groups:)", expected: 0) {
                Benchmark.consume(Conformance.Hashing.violation(groups: groups))
            }
        }

        @Test
        func `an order that keeps the laws is checked without allocating`() {
            Self.record("Conformance.Order.violation(ascending:)", expected: 0) {
                Benchmark.consume(Conformance.Order.violation(ascending: elements))
            }
        }

        @Test
        func `a representation that keeps the laws is checked without allocating`() {
            Self.record("Conformance.Representation.violation(pairs:refused:)", expected: 0) {
                Benchmark.consume(Conformance.Representation.violation(pairs: raws, refused: unknown))
            }
        }

        @Test
        func `a sequence that keeps the laws is checked without allocating`() {
            Self.record("Conformance.Sequence.violation(of:contents:)", expected: 0) {
                Benchmark.consume(Conformance.Sequence.violation(of: elements, contents: elements))
            }
        }
    }
#endif
