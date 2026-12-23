extension Conformance {
    public enum Representation {}
}

extension Conformance.Representation {
    @inlinable
    public static func violation<Value: RawRepresentable & Equatable>(
        pairs: [(value: Value, raw: Value.RawValue)],
        refused: [Value.RawValue]
    ) -> Conformance.Violation? where Value.RawValue: Equatable {
        for (value, raw) in pairs {
            if let violation = value.violation(raw: raw) { return violation }
            guard let represented = Value(rawValue: raw) else { return .init("\(raw) is refused, not \(value)") }
            if represented != value { return .init("\(raw) gives \(represented), not \(value)") }
        }
        for raw in refused {
            if let value = Value(rawValue: raw) { return .init("\(raw) gives \(value) and is not refused") }
        }
        return nil
    }
}

extension RawRepresentable where RawValue: Equatable {
    @inlinable
    func violation(raw: RawValue) -> Conformance.Violation? {
        self.rawValue == raw ? nil : .init("the raw value of \(self) is \(self.rawValue), not \(raw)")
    }
}
