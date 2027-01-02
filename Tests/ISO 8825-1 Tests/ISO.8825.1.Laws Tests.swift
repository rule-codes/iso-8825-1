import ISO_8824_1
import ISO_8825_1
import ISO_8825_1_Test_Support
import Testing

@Suite
struct `ISO.8825.1.Laws Tests` {
    typealias Laws = ISO.`8825`.`1`.Laws

    static let fifty: [UInt8] = [0x02, 0x01, 0x32]
    static let truncated: [UInt8] = [0x02, 0x05]
    static let tag = ISO.`8824`.`1`.Identifier(tagWithNumber: 3, tagClass: .contextSpecific)

    @Test
    func `a value is written the same way at each time, and reads as one node`() {
        #expect(Laws.distinguished(Percentage(50)))
        #expect(Laws.basic(Percentage(50)))
        #expect(!Laws.distinguished(Percentage(101)))
        #expect(!Laws.basic(Percentage(101)))
    }

    @Test
    func `bytes and the node parsed from them read as one value, under either rules`() {
        #expect(Laws.parsed(Percentage.self, from: Self.fifty))
        #expect(Laws.agreement(Percentage.self, on: Self.fifty))
        #expect(!Laws.parsed(Percentage.self, from: Self.truncated))
        #expect(!Laws.agreement(Percentage.self, on: Self.truncated))
    }

    @Test
    func `a value reads back under the identifier it was written with`() {
        #expect(Laws.tagged(Percentage(50), as: Self.tag))
        #expect(Laws.retagged(Percentage(50), as: Self.tag))
        #expect(!Laws.tagged(Percentage(101), as: Self.tag))
        #expect(!Laws.retagged(Percentage(101), as: Self.tag))
    }

    @Test(arguments: [Int.min, -129, -128, -1, 0, 127, 128, Int.max])
    func `an integer reads back under either rules`(value: Int) {
        #expect(Laws.integer(value))
    }

    @Test(arguments: [0, 127, 128, UInt.max])
    func `an unsigned integer reads back under either rules`(value: UInt) {
        #expect(Laws.integer(value))
    }

    @Test
    func `an error of the encoding arrives as the failure made of it`() {
        #expect(Laws.carried(.unsupportedFieldLength(reason: "eight"), as: Percentage.Failure.self))
    }
}
