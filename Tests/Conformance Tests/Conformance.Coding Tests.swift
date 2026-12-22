import Conformance
import Foundation
import Testing

@Suite struct `Conformance.Coding Tests` {
    private func violation<Value: Codable & Equatable>(
        _ pairs: [(value: Value, text: String)],
        refused: [String] = []
    ) -> Conformance.Violation? {
        Conformance.Coding.violation(
            pairs: pairs,
            refused: refused,
            encode: { String(decoding: try JSONEncoder().encode($0), as: UTF8.self) },
            decode: { try JSONDecoder().decode(Value.self, from: Data($0.utf8)) }
        )
    }

    @Test func `an encoding that is not the known text is named`() {
        #expect(violation([(Plain(value: 1), "[1]")])?.description == #"1 encodes to {"value":1}, not [1]"#)
    }

    @Test func `a value that does not encode is named`() {
        #expect(violation([(Mute(), "{}")])?.description == "mute does not encode: refused")
    }

    @Test func `a decoding that gives another value is named`() {
        #expect(violation([(Forgetful(value: 1), #"{"value":1}"#)])?.description == #"{"value":1} decodes to 0, not 1"#)
    }

    @Test func `a known text that does not decode is named`() {
        #expect(violation([(Deaf(), "{}")])?.description == "{} does not decode: refused")
    }

    @Test func `a malformed text that decodes is named`() {
        #expect(
            violation([(Lenient(value: 1), #"{"value":1}"#)], refused: ["{}"])?.description == "{} decodes to 0 and is not refused"
        )
    }

    @Test func `a coding that keeps the laws has no violation`() {
        #expect(violation([(Plain(value: 1), #"{"value":1}"#)], refused: ["{}", "", #"{"value":"1"}"#]) == nil)
    }
}

private enum Refusal: Swift.Error {
    case refused
}

private enum Key: CodingKey {
    case value
}

private struct Plain: Codable, Equatable, CustomStringConvertible {
    let value: Int

    var description: String { "\(value)" }
}

private struct Mute: Codable, Equatable, CustomStringConvertible {
    var description: String { "mute" }

    init() {}

    init(from decoder: any Decoder) throws {}

    func encode(to encoder: any Encoder) throws { throw Refusal.refused }
}

private struct Deaf: Codable, Equatable {
    init() {}

    init(from decoder: any Decoder) throws { throw Refusal.refused }

    func encode(to encoder: any Encoder) throws { _ = encoder.container(keyedBy: Key.self) }
}

private struct Forgetful: Codable, Equatable, CustomStringConvertible {
    let value: Int

    var description: String { "\(value)" }

    init(value: Int) { self.value = value }

    init(from decoder: any Decoder) throws { value = 0 }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: Key.self)
        try container.encode(value, forKey: .value)
    }
}

private struct Lenient: Codable, Equatable, CustomStringConvertible {
    let value: Int

    var description: String { "\(value)" }

    init(value: Int) { self.value = value }

    init(from decoder: any Decoder) throws {
        value = try decoder.container(keyedBy: Key.self).decodeIfPresent(Int.self, forKey: .value) ?? 0
    }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: Key.self)
        try container.encode(value, forKey: .value)
    }
}
