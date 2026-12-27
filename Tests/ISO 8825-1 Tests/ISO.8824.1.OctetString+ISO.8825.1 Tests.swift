import ISO_8824_1
import ISO_8825_1
import Testing

@Suite
struct `ISO.8824.1.OctetString+ISO.8825.1 Tests` {
    typealias OctetString = ISO.`8824`.`1`.OctetString

    @Test(
        arguments: [
            ([0x24, 0x00], []),
            ([0x24, 0x03, 0x04, 0x01, 0x41], [0x41]),
            ([0x24, 0x06, 0x04, 0x01, 0x41, 0x04, 0x01, 0x42], [0x41, 0x42]),
            ([0x24, 0x80, 0x04, 0x01, 0x41, 0x04, 0x00, 0x24, 0x03, 0x04, 0x01, 0x42, 0x04, 0x01, 0x43, 0x00, 0x00], [0x41, 0x42, 0x43]),
        ] as [([UInt8], ArraySlice<UInt8>)]
    )
    func `the segments of a constructed OCTET STRING are joined in order`(encoded: [UInt8], content: ArraySlice<UInt8>) throws {
        #expect(try OctetString(berEncoded: encoded).bytes == content)
    }

    @Test
    func `a value or a segment under another tag is refused`() {
        #expect(throws: ISO.`8824`.`1`.Error.unexpectedFieldType(.null)) { try OctetString(berEncoded: [0x05, 0x00]) }
        #expect(throws: ISO.`8824`.`1`.Error.unexpectedFieldType(.null)) { try OctetString(berEncoded: [0x24, 0x04, 0x04, 0x00, 0x05, 0x00]) }
    }
}
