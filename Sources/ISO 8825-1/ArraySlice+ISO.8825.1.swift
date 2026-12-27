public import ISO_8824_1

extension ArraySlice: ISO.`8825`.`1`.DER.Serializable where Element == UInt8 {}

extension ArraySlice: ISO.`8825`.`1`.DER.Parseable where Element == UInt8 {}

extension ArraySlice: ISO.`8825`.`1`.DER.ImplicitlyTaggable where Element == UInt8 {}

extension ArraySlice: ISO.`8825`.`1`.BER.Serializable where Element == UInt8 {}

extension ArraySlice: ISO.`8825`.`1`.BER.Parseable where Element == UInt8 {}

extension ArraySlice: ISO.`8825`.`1`.BER.ImplicitlyTaggable where Element == UInt8 {}

extension ArraySlice: ISO.`8825`.`1`.Integer.Representable where Element == UInt8 {
    @inlinable
    public init(derIntegerBytes: ArraySlice<UInt8>) throws(ISO.`8824`.`1`.Error) {
        self = derIntegerBytes
    }

    @inlinable
    public init(berIntegerBytes: ArraySlice<UInt8>) throws(ISO.`8824`.`1`.Error) {
        self = berIntegerBytes
    }
}

extension ArraySlice where Element == UInt8 {
    @inlinable
    package func _upTo(_ rest: Self) -> Self {
        self[..<Swift.max(self.startIndex, Swift.min(rest.startIndex, self.endIndex))]
    }

    @inlinable
    package mutating func _popEndMarker() -> Bool {
        guard self.first == 0, self.dropFirst().first == 0 else {
            return false
        }
        self = self.dropFirst(2)
        return true
    }

    @inlinable
    package mutating func _readLength(_ minimalEncoding: Bool) throws(ISO.`8824`.`1`.Error) -> ISO.`8825`.`1`.Length? {
        guard let firstByte = self.popFirst() else {
            return nil
        }

        switch firstByte {
        case 0x80:
            return .indefinite

        case let val where val & 0x80 == 0x80:

            let fieldLength = Int(val & 0x7F)
            guard self.count >= fieldLength else {
                return nil
            }

            let lengthBytes = self.prefix(fieldLength)
            self = self.dropFirst(fieldLength)
            let length = try UInt(bigEndianBytes: lengthBytes)

            if minimalEncoding {
                guard length > 0x7F else {
                    throw ISO.`8824`.`1`.Error.unsupportedFieldLength(
                        reason:
                            "Field length encoded in long form, but DER requires \(length) to be encoded in short form"
                    )
                }

                guard lengthBytes.first != 0 else {
                    throw ISO.`8824`.`1`.Error.unsupportedFieldLength(
                        reason: "Field length encoded in excessive number of bytes"
                    )
                }
            }

            return .definite(length)

        case let val:

            return .definite(UInt(val))
        }
    }
}
