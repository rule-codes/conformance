extension Conformance {
    public struct Violation: Hashable, Sendable, CustomStringConvertible {
        public let description: String

        @usableFromInline
        init(_ description: String) {
            self.description = description
        }
    }
}
