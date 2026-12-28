public import ISO_8824_1
public import ISO_8825_1

/// The bytes libFuzzer gives, as an array.
public func input(_ data: UnsafePointer<UInt8>?, _ size: Int) -> [UInt8] {
    guard let data = unsafe data else { return [] }
    return unsafe Array(UnsafeBufferPointer(start: data, count: size))
}

/// Reads every universal primitive node of a tree as the value of its type, under the given rules. A value that was
/// read is written in DER and reads again as the same value.
public struct Values {

    private let basic: Bool

    public init(basic: Bool) {
        self.basic = basic
    }

    public func read(_ node: ISO.`8825`.`1`.Node) {
        if case .constructed(let children) = node.content {
            for child in children { read(child) }
        }
        guard node.identifier.tagClass == .universal else { return }
        switch node.identifier.tagNumber {
        case 1: check(Bool.self, node)
        case 2:
            check(Int8.self, node)
            check(Int64.self, node)
            check(UInt64.self, node)
        case 3: check(ISO.`8824`.`1`.BitString.self, node)
        case 4: check(ISO.`8824`.`1`.OctetString.self, node)
        case 5: check(ISO.`8824`.`1`.Null.self, node)
        case 6: check(ISO.`8824`.`1`.ObjectIdentifier.self, node)
        case 12: check(ISO.`8824`.`1`.UTF8String.self, node)
        case 18: check(ISO.`8824`.`1`.NumericString.self, node)
        case 19: check(ISO.`8824`.`1`.PrintableString.self, node)
        case 20: check(ISO.`8824`.`1`.TeletexString.self, node)
        case 22: check(ISO.`8824`.`1`.IA5String.self, node)
        case 23: check(ISO.`8824`.`1`.UTCTime.self, node)
        case 24: check(ISO.`8824`.`1`.GeneralizedTime.self, node)
        case 26: check(ISO.`8824`.`1`.VisibleString.self, node)
        case 28: check(ISO.`8824`.`1`.UniversalString.self, node)
        case 30: check(ISO.`8824`.`1`.BMPString.self, node)
        default: break
        }
    }

    private func check<Value>(_ type: Value.Type, _ node: ISO.`8825`.`1`.Node)
    where Value: ISO.`8825`.`1`.BER.Parseable & ISO.`8825`.`1`.DER.Serializable & Equatable {
        let value: Value
        do throws(Value.ASN1Failure) {
            value = try basic ? Value(berEncoded: node) : Value(derEncoded: node)
        } catch {
            return
        }

        var serializer = ISO.`8825`.`1`.DER.Serializer()
        do throws(Value.ASN1Failure) {
            try serializer.serialize(value)
        } catch {
            preconditionFailure("a \(Value.self) that was read is not written: \(error)")
        }
        let written = serializer.serializedBytes
        do {
            let again = try Value(derEncoded: ISO.`8825`.`1`.DER.parse(written))
            precondition(again == value, "a written \(Value.self) reads as another value")
        } catch {
            preconditionFailure("a written \(Value.self) is refused: \(error)")
        }
        if !basic {
            precondition(written[...] == node.encodedBytes, "a \(Value.self) read as DER is written with other bytes")
        }
    }
}
