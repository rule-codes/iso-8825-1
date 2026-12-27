public import ISO_8824_1

extension ISO.`8824`.`1`.OctetString: ISO.`8825`.`1`.DER.ImplicitlyTaggable, ISO.`8825`.`1`.BER.ImplicitlyTaggable {
    @inlinable
    public init(
        derEncoded node: ISO.`8825`.`1`.Node,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {
        guard node.identifier == identifier else {
            throw ISO.`8824`.`1`.Error.unexpectedFieldType(node.identifier)
        }

        guard case .primitive(let content) = node.content else {
            throw ISO.`8824`.`1`.Error.invalidASN1Object(
                reason: "OctetString encoded with constructed encoding"
            )
        }

        self.init(contentBytes: content)
    }

    @inlinable
    public init(
        berEncoded node: ISO.`8825`.`1`.Node,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {
        guard node.identifier == identifier else {
            throw ISO.`8824`.`1`.Error.unexpectedFieldType(node.identifier)
        }

        switch node.content {
        case .constructed(let nodes):
            var segments = nodes.makeIterator()
            guard let first = segments.next() else {
                self.init(contentBytes: [])
                return
            }

            let head = try ISO.`8824`.`1`.OctetString(berEncoded: first)
            guard let second = segments.next() else {
                self.init(contentBytes: head.bytes)
                return
            }

            var flattened: [UInt8] = []
            flattened.reserveCapacity(node.encodedBytes.count)
            flattened += head.bytes
            flattened += try ISO.`8824`.`1`.OctetString(berEncoded: second).bytes
            while let segment = segments.next() {
                flattened += try ISO.`8824`.`1`.OctetString(berEncoded: segment).bytes
            }

            self.init(contentBytes: ArraySlice(flattened))

        case .primitive(let content):
            self.init(contentBytes: content)
        }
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
