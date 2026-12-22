extension Conformance {
    public enum Representation {}
}

extension Conformance.Representation {
    public static func violation<Value: RawRepresentable & Equatable>(
        pairs: [(value: Value, raw: Value.RawValue)],
        refused: [Value.RawValue]
    ) -> String? where Value.RawValue: Equatable {
        for (value, raw) in pairs {
            if let violation = value.violation(raw: raw) { return violation }
            guard let represented = Value(rawValue: raw) else { return "\(raw) is refused, not \(value)" }
            if represented != value { return "\(raw) gives \(represented), not \(value)" }
        }
        for raw in refused {
            if let value = Value(rawValue: raw) { return "\(raw) gives \(value) and is not refused" }
        }
        return nil
    }
}

extension RawRepresentable where RawValue: Equatable {
    fileprivate func violation(raw: RawValue) -> String? {
        self.rawValue == raw ? nil : "the raw value of \(self) is \(self.rawValue), not \(raw)"
    }
}
