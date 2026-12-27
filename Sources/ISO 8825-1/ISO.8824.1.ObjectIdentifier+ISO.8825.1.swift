public import ISO_8824_1

extension ISO.`8824`.`1`.ObjectIdentifier: ISO.`8825`.`1`.DER.ImplicitlyTaggable, ISO.`8825`.`1`.BER
        .ImplicitlyTaggable
{
    @inlinable
    public init(
        derEncoded node: ISO.`8825`.`1`.Node,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {
        guard node.identifier == identifier else {
            throw ISO.`8824`.`1`.Error.unexpectedFieldType(node.identifier)
        }

        guard case .primitive(let content) = node.content else {
            throw ISO.`8824`.`1`.Error.invalidASN1Object(reason: "OID encoded with constructed encoding")
        }

        try self.init(encodedForm: content)
    }

    @inlinable
    public init(
        berEncoded node: ISO.`8825`.`1`.Node,
        withIdentifier identiifer: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {
        try self.init(derEncoded: node, withIdentifier: identiifer)
    }

    @inlinable
    public func serialize(
        into coder: inout ISO.`8825`.`1`.DER.Serializer,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {
        coder.appendPrimitiveNode(identifier: identifier) { bytes in
            bytes.append(contentsOf: self.bytes)
        }
    }
}
