import ISO_8825_1
import Random
import Standard_Library_Extensions_Test_Support
import Testing

extension Random.Splitmix64 {
    mutating func bytes(upTo limit: Int) -> [UInt8] {
        (0..<Int.random(in: 0...limit, using: &self)).map { _ in UInt8.random(in: .min ... .max, using: &self) }
    }
}

@Suite(.hang)
struct `Fuzz Tests` {
    @Test
    func `random bytes are parsed or refused as DER and BER, never crash`() {
        var random = Random.Splitmix64(seed: 0xde4)
        for _ in 0..<50_000 {
            let bytes = random.bytes(upTo: 64)
            _ = Result { try ISO.`8825`.`1`.DER.parse(bytes) }
            _ = Result { try ISO.`8825`.`1`.BER.parse(bytes) }
        }
    }

    @Test
    func `deep nesting and lengths larger than the input are refused, never crash`() {
        var deep: [UInt8] = []
        for _ in 0..<50_000 { deep += [0x30, 0x80] }
        _ = Result { try ISO.`8825`.`1`.BER.parse(deep) }
        _ = Result { try ISO.`8825`.`1`.DER.parse(deep) }
        #expect(throws: (any Swift.Error).self) { try ISO.`8825`.`1`.DER.parse([0x04, 0x88, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff]) }
        #expect(throws: (any Swift.Error).self) { try ISO.`8825`.`1`.DER.parse([0x04, 0x84, 0x7f, 0xff, 0xff, 0xff, 0x00]) }
    }
}
