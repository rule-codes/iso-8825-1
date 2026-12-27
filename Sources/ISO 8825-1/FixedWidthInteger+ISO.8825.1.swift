public import ISO_8824_1

extension Swift.FixedWidthInteger {
    @inlinable
    package init<Bytes: Swift.Collection>(bigEndianBytes bytes: Bytes) throws(ISO.`8824`.`1`.Error)
    where Bytes.Element == UInt8 {
        guard bytes.count <= (Self.bitWidth / 8) else {
            throw ISO.`8824`.`1`.Error.invalidASN1Object(
                reason: "Unable to treat \(bytes.count) bytes as a \(Self.self)"
            )
        }

        self = 0

        for byte in bytes {
            self = (self << 8) | Self(truncatingIfNeeded: byte)
        }
    }
}
