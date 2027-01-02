public import ISO_8824_1
public import ISO_8825_1

extension ISO.`8825`.`1` {
    public enum Laws {}
}

extension ISO.`8825`.`1`.Laws {
    public static func distinguished<Value: ISO.`8825`.`1`.DER.Serializable>(_ value: Value) -> Bool {
        do {
            var first = ISO.`8825`.`1`.DER.Serializer()
            var second = ISO.`8825`.`1`.DER.Serializer()
            try first.serialize(value)
            try second.serialize(value)
            let node = try ISO.`8825`.`1`.DER.parse(first.serializedBytes)
            return first.serializedBytes == second.serializedBytes && Array(node.encodedBytes) == first.serializedBytes
        } catch {
            return false
        }
    }

    public static func basic<Value: ISO.`8825`.`1`.BER.Serializable>(_ value: Value) -> Bool {
        do {
            var coder = ISO.`8825`.`1`.DER.Serializer()
            try coder.serialize(value)
            let node = try ISO.`8825`.`1`.BER.parse(coder.serializedBytes)
            return Array(node.encodedBytes) == coder.serializedBytes
        } catch {
            return false
        }
    }

    public static func parsed<Value: ISO.`8825`.`1`.DER.Parseable & Equatable>(
        _: Value.Type = Value.self,
        from bytes: [UInt8]
    ) -> Bool {
        do {
            let node = try ISO.`8825`.`1`.DER.parse(bytes)
            return try Value(derEncoded: bytes) == Value(derEncoded: node)
        } catch {
            return false
        }
    }

    public static func agreement<Value: ISO.`8825`.`1`.BER.Parseable & Equatable>(
        _: Value.Type = Value.self,
        on bytes: [UInt8]
    ) -> Bool {
        do {
            return try Value(berEncoded: bytes) == Value(derEncoded: bytes)
        } catch {
            return false
        }
    }

    public static func tagged<Value: ISO.`8825`.`1`.DER.ImplicitlyTaggable & Equatable>(
        _ value: Value,
        as identifier: ISO.`8824`.`1`.Identifier
    ) -> Bool {
        do {
            var coder = ISO.`8825`.`1`.DER.Serializer()
            try value.serialize(into: &coder, withIdentifier: identifier)
            let node = try ISO.`8825`.`1`.DER.parse(coder.serializedBytes)
            let decoded = try Value(derEncoded: node, withIdentifier: identifier)
            return node.identifier == identifier && decoded == value
        } catch {
            return false
        }
    }

    public static func retagged<Value: ISO.`8825`.`1`.BER.ImplicitlyTaggable & Equatable>(
        _ value: Value,
        as identifier: ISO.`8824`.`1`.Identifier
    ) -> Bool {
        do {
            var coder = ISO.`8825`.`1`.DER.Serializer()
            try value.serialize(into: &coder, withIdentifier: identifier)
            let node = try ISO.`8825`.`1`.BER.parse(coder.serializedBytes)
            return try Value(berEncoded: node, withIdentifier: identifier) == value
        } catch {
            return false
        }
    }

    public static func integer<Value: ISO.`8825`.`1`.Integer.Representable & Equatable>(_ value: Value) -> Bool {
        do {
            var coder = ISO.`8825`.`1`.DER.Serializer()
            try coder.serialize(value)
            let node = try ISO.`8825`.`1`.DER.parse(coder.serializedBytes)
            return try Value(derEncoded: node) == value && Value(berEncoded: node) == value
        } catch {
            return false
        }
    }

    public static func carried<Failure: ISO.`8825`.`1`.Failure & Equatable>(
        _ error: ISO.`8824`.`1`.Error,
        as _: Failure.Type = Failure.self
    ) -> Bool {
        do throws(Failure) {
            try Failure.encoding { () throws(ISO.`8824`.`1`.Error) in throw error }
            return false
        } catch let thrown {
            return thrown == Failure(error)
        }
    }
}
