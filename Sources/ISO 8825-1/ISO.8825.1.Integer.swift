public import ISO_8824_1

extension ISO.`8825`.`1` {

    public enum Integer {}
}

@available(*, unavailable)
extension ISO.`8825`.`1`.Integer: Sendable {}

extension Span<UInt8> {
    @inlinable
    package var _leadingExcessCount: Int {
        var excess = 0
        var previous: UInt8?
        for index in indices {
            let byte = self[index]
            if let previous {
                guard previous == (byte._topBitSet ? 0xFF : 0) else { return excess }
                excess = index
            }
            previous = byte
        }
        return excess
    }
}

extension UInt8 {
    @inlinable
    package var _topBitSet: Bool {
        return (self & 0x80) != 0
    }
}
