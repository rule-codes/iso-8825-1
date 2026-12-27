import ISO_8824_1
import ISO_8825_1
import Testing

@Suite
struct `ISO.8825.1.DER.Serializer Tests` {
    typealias Serializer = ISO.`8825`.`1`.DER.Serializer

    struct Raw: ISO.`8825`.`1`.DER.Serializable {
        var bytes: [UInt8]

        func serialize(into coder: inout Serializer) throws(ISO.`8824`.`1`.Error) {
            coder.serializeRawBytes(bytes)
        }
    }

    struct Clearing: ISO.`8825`.`1`.DER.Serializable {
        var clears: Bool

        func serialize(into coder: inout Serializer) throws(ISO.`8824`.`1`.Error) {
            if clears { coder = Serializer() }
            coder.serializeRawBytes([0x05, 0x00])
        }
    }

    @Test(
        arguments: [
            (0, [0x00]), (1, [0x01]), (127, [0x7F]), (128, [0x81, 0x80]), (255, [0x81, 0xFF]), (256, [0x82, 0x01, 0x00]),
            (65535, [0x82, 0xFF, 0xFF]), (65536, [0x83, 0x01, 0x00, 0x00]),
        ] as [(Int, [UInt8])]
    )
    func `the length takes one octet up to 127 and as few as it can above`(count: Int, length: [UInt8]) throws {
        let content = (0..<count).map { UInt8(truncatingIfNeeded: $0) }
        var serializer = Serializer()
        serializer.serializeRawBytes([0xAA])
        serializer.appendPrimitiveNode(identifier: .octetString) { $0.append(contentsOf: content) }
        serializer.serializeRawBytes([0xBB])
        #expect(serializer.serializedBytes == [0xAA, 0x04] + length + content + [0xBB])
    }

    @Test
    func `a writer that removes what stood before its content leaves an empty node after the bytes that remain`() {
        for (left, written) in [(0, []), (2, [0x05, 0x00]), (3, [0x05, 0x00]), (4, [0x05, 0x00])] as [(Int, [UInt8])] {
            var serializer = Serializer()
            serializer.serializeRawBytes([0x05, 0x00])
            serializer.appendPrimitiveNode(identifier: .octetString) { $0.removeLast($0.count - left) }
            #expect(serializer.serializedBytes == written + [0x04, 0x00])
        }
        var serializer = Serializer()
        serializer.appendConstructedNode(identifier: .sequence) { $0 = Serializer() }
        #expect(serializer.serializedBytes == [0x30, 0x00])
    }

    @Test
    func `SET OF is written in ascending order, a shorter encoding before one that continues it`() throws {
        var serializer = Serializer()
        try serializer.serializeSetOf([Raw(bytes: [0x02, 0x01]), Raw(bytes: [0x01, 0x07]), Raw(bytes: [0x01]), Raw(bytes: [])])
        #expect(serializer.serializedBytes == [0x31, 0x05, 0x01, 0x01, 0x07, 0x02, 0x01])
    }

    @Test
    func `an element of a SET OF that clears the serializer takes away what stood before it`() throws {
        var serializer = Serializer()
        try serializer.serializeSetOf([Clearing(clears: false), Clearing(clears: false), Clearing(clears: true)])
        #expect(serializer.serializedBytes == [0x31, 0x02, 0x05, 0x00])
    }
}
