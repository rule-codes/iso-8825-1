import Fuzz_Support
import ISO_8825_1

/// Reads BER: the tree of nodes and the values of its universal nodes. A tree that was read, written with definite
/// lengths, reads again and is written the same.
@c(LLVMFuzzerTestOneInput)
public func fuzz(_ data: UnsafePointer<UInt8>?, _ size: Int) -> CInt {
    let bytes = unsafe input(data, size)
    let node: ISO.`8825`.`1`.Node
    do {
        node = try ISO.`8825`.`1`.BER.parse(bytes)
    } catch {
        return 0
    }

    var serializer = ISO.`8825`.`1`.DER.Serializer()
    serializer.serialize(node)
    let written = serializer.serializedBytes
    do {
        let again = try ISO.`8825`.`1`.BER.parse(written)
        var repeated = ISO.`8825`.`1`.DER.Serializer()
        repeated.serialize(again)
        precondition(repeated.serializedBytes == written, "a written tree is written otherwise the second time")
    } catch {
        preconditionFailure("a written tree is refused: \(error)")
    }

    Values(basic: true).read(node)
    return 0
}
