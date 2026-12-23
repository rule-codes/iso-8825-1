import ISO_8825_1
import Testing

@Suite
struct `ISO 8825-1 Tests` {
    @Test
    func `the module parses a null at the path of part 1`() throws {
        let node = try ISO.`8825`.`1`.DER.parse([0x05, 0x00])
        #expect(node.encodedBytes == [0x05, 0x00])
    }
}
