#if !hasFeature(Embedded)
    extension Conformance {
        public enum Coding {}
    }

    extension Conformance.Coding {
        @inlinable
        public static func violation<Value: Codable & Equatable, Encoding: Swift.Error, Decoding: Swift.Error>(
            pairs: [(value: Value, text: String)],
            refused: [String],
            encode: (Value) throws(Encoding) -> String,
            decode: (String) throws(Decoding) -> Value
        ) -> Conformance.Violation? {
            for (value, text) in pairs {
                do throws(Encoding) {
                    let encoded = try encode(value)
                    if encoded != text { return .init("\(value) encodes to \(encoded), not \(text)") }
                } catch {
                    return .init("\(value) does not encode: \(error)")
                }
                do throws(Decoding) {
                    let decoded = try decode(text)
                    if decoded != value { return .init("\(text) decodes to \(decoded), not \(value)") }
                } catch {
                    return .init("\(text) does not decode: \(error)")
                }
            }
            for text in refused {
                do throws(Decoding) {
                    let decoded = try decode(text)
                    return .init("\(text) decodes to \(decoded) and is not refused")
                } catch {}
            }
            return nil
        }
    }
#endif
