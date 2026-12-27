import ISO_8824_1
import ISO_8825_1
import Testing

@Suite
struct `Bool+ISO.8825.1 Tests` {
    typealias Error = ISO.`8824`.`1`.Error

    @Test
    func `DER reads 0x00 as false, 0xFF as true and refuses every other byte`() throws {
        #expect(try Bool(derEncoded: [0x01, 0x01, 0x00]) == false)
        #expect(try Bool(derEncoded: [0x01, 0x01, 0xFF]) == true)
        for byte in UInt8(0x01)...0xFE {
            let error = #expect(throws: Error.self) { try Bool(derEncoded: [0x01, 0x01, byte]) }
            #expect(error?.code == .invalidASN1Object)
        }
    }

    @Test
    func `BER reads 0x00 as false and every other byte as true`() throws {
        #expect(try Bool(berEncoded: [0x01, 0x01, 0x00]) == false)
        for byte in UInt8(0x01)...0xFF {
            #expect(try Bool(berEncoded: [0x01, 0x01, byte]) == true)
        }
    }

    @Test(arguments: [[0x01, 0x00], [0x01, 0x02, 0xFF, 0xFF]] as [[UInt8]])
    func `a BOOLEAN of no octets or of two is refused`(bytes: [UInt8]) {
        #expect(throws: Error.self) { try Bool(derEncoded: bytes) }
        #expect(throws: Error.self) { try Bool(berEncoded: bytes) }
    }

    @Test
    func `a value under another tag is no BOOLEAN`() {
        let integer: [UInt8] = [0x02, 0x01, 0x00]
        #expect(throws: Error.unexpectedFieldType(.integer)) { try Bool(derEncoded: integer) }
        #expect(throws: Error.unexpectedFieldType(.integer)) { try Bool(berEncoded: integer) }
    }
}
