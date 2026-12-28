import Fuzz_Support
import ISO_8825_1

/// Reads DER: the tree of nodes and the values of its universal nodes. A tree that was read is written with the same
/// bytes, since DER gives a value one encoding.
@c(LLVMFuzzerTestOneInput)
public func fuzz(_ data: UnsafePointer<UInt8>?, _ size: Int) -> CInt {
    let bytes = unsafe input(data, size)
    let node: ISO.`8825`.`1`.Node
    do {
        node = try ISO.`8825`.`1`.DER.parse(bytes)
    } catch {
        return 0
    }

    var serializer = ISO.`8825`.`1`.DER.Serializer()
    serializer.serialize(node)
    precondition(serializer.serializedBytes == bytes, "a DER tree is written with other bytes")

    Values(basic: false).read(node)
    return 0
}
