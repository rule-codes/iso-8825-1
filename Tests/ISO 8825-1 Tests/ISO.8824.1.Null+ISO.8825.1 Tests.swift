import ISO_8824_1
import ISO_8825_1
import Testing

@Suite
struct `ISO.8824.1.Null+ISO.8825.1 Tests` {
    typealias Null = ISO.`8824`.`1`.Null
    typealias Error = ISO.`8824`.`1`.Error

    @Test
    func `NULL reads from its tag without content`() throws {
        #expect(try Null(derEncoded: [0x05, 0x00]) == Null())
        #expect(try Null(berEncoded: [0x05, 0x00]) == Null())
    }

    @Test
    func `NULL with content is refused`() {
        let error = #expect(throws: Error.self) { try Null(derEncoded: [0x05, 0x01, 0x00]) }
        #expect(error?.code == .invalidASN1Object)
    }

    @Test
    func `an empty value under another tag is no NULL`() {
        #expect(throws: Error.unexpectedFieldType(.octetString)) { try Null(derEncoded: [0x04, 0x00]) }
    }
}
