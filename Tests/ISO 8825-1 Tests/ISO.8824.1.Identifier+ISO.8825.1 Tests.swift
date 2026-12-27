import ISO_8824_1
import ISO_8825_1
import Testing

@Suite
struct `ISO.8824.1.Identifier+ISO.8825.1 Tests` {
    typealias DER = ISO.`8825`.`1`.DER
    typealias Identifier = ISO.`8824`.`1`.Identifier

    @Test(
        arguments: [
            (.integer, [0x02], [0x22]),
            (Identifier(tagWithNumber: 1, tagClass: .application), [0x41], [0x61]),
            (Identifier(tagWithNumber: 0, tagClass: .contextSpecific), [0x80], [0xA0]),
            (Identifier(tagWithNumber: 30, tagClass: .private), [0xDE], [0xFE]),
            (Identifier(tagWithNumber: 31, tagClass: .universal), [0x1F, 0x1F], [0x3F, 0x1F]),
            (Identifier(tagWithNumber: 31, tagClass: .contextSpecific), [0x9F, 0x1F], [0xBF, 0x1F]),
            (Identifier(tagWithNumber: 127, tagClass: .application), [0x5F, 0x7F], [0x7F, 0x7F]),
            (Identifier(tagWithNumber: 128, tagClass: .private), [0xDF, 0x81, 0x00], [0xFF, 0x81, 0x00]),
        ] as [(Identifier, [UInt8], [UInt8])]
    )
    func `a tag number below 31 takes one octet and a larger one follows its class in groups of seven bits`(
        identifier: Identifier,
        primitive: [UInt8],
        constructed: [UInt8]
    ) throws {
        var serializer = DER.Serializer()
        serializer.appendPrimitiveNode(identifier: identifier) { _ in }
        #expect(serializer.serializedBytes == primitive + [0x00])
        #expect(try DER.parse(primitive + [0x00]).identifier == identifier)

        serializer = DER.Serializer()
        serializer.appendConstructedNode(identifier: identifier) { _ in }
        #expect(serializer.serializedBytes == constructed + [0x00])
        #expect(try DER.parse(constructed + [0x00]).identifier == identifier)
    }

    static func members(_ content: [UInt8]) throws -> [Identifier] {
        let node = try DER.parse([0x31, UInt8(content.count)] + content)
        return try DER.set(node, identifier: .set) { nodes throws(ISO.`8824`.`1`.Error) in
            var identifiers: [Identifier] = []
            while let node = nodes.next() { identifiers.append(node.identifier) }
            return identifiers
        }
    }

    @Test
    func `the members of a SET stand by class and then by tag number`() throws {
        #expect(try Self.members([]) == [])
        #expect(try Self.members([0x02, 0x00, 0x04, 0x00]) == [.integer, .octetString])
        #expect(try Self.members([0x1E, 0x00, 0x41, 0x00, 0x80, 0x00, 0xC0, 0x00]).map(\.tagClass) == [.universal, .application, .contextSpecific, .private])
    }

    @Test(arguments: [[0x04, 0x00, 0x02, 0x00], [0x02, 0x00, 0x02, 0x00], [0x80, 0x00, 0x41, 0x00], [0xC0, 0x00, 0x80, 0x00]] as [[UInt8]])
    func `a SET with members out of that order, or two of one tag, is refused`(content: [UInt8]) {
        let error = #expect(throws: ISO.`8824`.`1`.Error.self) { try Self.members(content) }
        #expect(error?.code == .invalidASN1Object)
    }
}
