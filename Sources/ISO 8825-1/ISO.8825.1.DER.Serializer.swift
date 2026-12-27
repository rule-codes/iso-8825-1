public import ISO_8824_1

extension ISO.`8825`.`1`.DER {
    public struct Serializer: Sendable {
        @usableFromInline
        var _serializedBytes: [UInt8]

        @inlinable
        public init() {

            self._serializedBytes = []
        }
    }
}

extension ISO.`8825`.`1`.DER.Serializer {
    @inlinable
    public var serializedBytes: [UInt8] {
        self._serializedBytes
    }

    @inlinable
    public mutating func appendPrimitiveNode<E: Swift.Error>(
        identifier: ISO.`8824`.`1`.Identifier,
        _ contentWriter: (inout [UInt8]) throws(E) -> Void
    ) throws(E) {
        try self._appendNode(identifier: identifier, constructed: false) {
            (serializer: inout Self) throws(E) in
            try contentWriter(&serializer._serializedBytes)
        }
    }

    @inlinable
    public mutating func appendConstructedNode<E: Swift.Error>(
        identifier: ISO.`8824`.`1`.Identifier,
        _ contentWriter: (inout Self) throws(E) -> Void
    ) throws(E) {
        try self._appendNode(identifier: identifier, constructed: true, contentWriter)
    }

    @inlinable
    public mutating func serialize<T: ISO.`8825`.`1`.DER.Serializable>(
        _ node: T
    ) throws(T.ASN1Failure) {
        try node.serialize(into: &self)
    }

    @inlinable
    public mutating func serialize<T: ISO.`8825`.`1`.DER.Serializable>(
        _ node: T,
        explicitlyTaggedWithTagNumber tagNumber: UInt,
        tagClass: ISO.`8824`.`1`.Identifier.Class
    ) throws(T.ASN1Failure) {
        let identifier = ISO.`8824`.`1`.Identifier(tagWithNumber: tagNumber, tagClass: tagClass)
        return try self.serialize(node, explicitlyTaggedWithIdentifier: identifier)
    }

    @inlinable
    public mutating func serialize<T: ISO.`8825`.`1`.DER.Serializable>(
        _ node: T,
        explicitlyTaggedWithIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(T.ASN1Failure) {
        try self.appendConstructedNode(identifier: identifier) {
            (coder: inout Self) throws(T.ASN1Failure) in
            try coder.serialize(node)
        }
    }

    @inlinable
    public mutating func serializeOptionalImplicitlyTagged<T: ISO.`8825`.`1`.DER.Serializable>(
        _ node: T?
    ) throws(T.ASN1Failure) {
        if let node {
            try self.serialize(node)
        }
    }

    @inlinable
    public mutating func serializeOptionalImplicitlyTagged<T: ISO.`8825`.`1`.DER.ImplicitlyTaggable>(
        _ node: T?,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(T.ASN1Failure) {
        if let node {
            try node.serialize(into: &self, withIdentifier: identifier)
        }
    }

    @inlinable
    public mutating func serialize<E: Swift.Error>(
        explicitlyTaggedWithTagNumber tagNumber: UInt,
        tagClass: ISO.`8824`.`1`.Identifier.Class,
        _ block: (inout Self) throws(E) -> Void
    ) throws(E) {
        let identifier = ISO.`8824`.`1`.Identifier(tagWithNumber: tagNumber, tagClass: tagClass)
        try self.appendConstructedNode(identifier: identifier) {
            (coder: inout Self) throws(E) in
            try block(&coder)
        }
    }

    @inlinable
    public mutating func serializeSequenceOf<Elements: Swift.Sequence>(
        _ elements: Elements,
        identifier: ISO.`8824`.`1`.Identifier = .sequence
    ) throws(Elements.Element.ASN1Failure) where Elements.Element: ISO.`8825`.`1`.DER.Serializable {
        try self.appendConstructedNode(identifier: identifier) {
            (coder: inout Self) throws(Elements.Element.ASN1Failure) in
            for element in elements {
                try coder.serialize(element)
            }
        }
    }

    @inlinable
    public mutating func serializeSetOf<Elements: Swift.Sequence>(
        _ elements: Elements,
        identifier: ISO.`8824`.`1`.Identifier = .set
    ) throws(Elements.Element.ASN1Failure) where Elements.Element: ISO.`8825`.`1`.DER.Serializable {

        var intermediateSerializer = ISO.`8825`.`1`.DER.Serializer()
        var serializedRanges = try elements.map {
            (element: Elements.Element) throws(Elements.Element.ASN1Failure) -> Range<Int> in
            let start = intermediateSerializer._serializedBytes.count
            try intermediateSerializer.serialize(element)
            return start..<max(start, intermediateSerializer._serializedBytes.count)
        }

        let serializedBytes = intermediateSerializer._serializedBytes
        for index in serializedRanges.indices {
            serializedRanges[index] = serializedRanges[index].clamped(to: serializedBytes.indices)
        }
        serializedRanges.sort { lhs, rhs in
            asn1SetElementLessThan(serializedBytes[lhs], serializedBytes[rhs])
        }

        self.appendConstructedNode(identifier: identifier) { serializer in
            for range in serializedRanges {
                serializer.serializeRawBytes(serializedBytes[range])
            }
        }
    }

    @inlinable
    public mutating func serialize(_ node: ISO.`8825`.`1`.Node) {
        let identifier = node.identifier
        let constructed: Bool

        constructed =
            if case .constructed = node.content {
                true
            } else {
                false
            }

        self._appendNode(identifier: identifier, constructed: constructed) { coder in
            switch node.content {
            case .constructed(let nodes):
                for node in nodes {
                    coder.serialize(node)
                }

            case .primitive(let baseData):
                coder.serializeRawBytes(baseData)
            }
        }
    }

    @inlinable
    public mutating func serializeRawBytes<Bytes: Swift.Sequence>(_ bytes: Bytes)
    where Bytes.Element == UInt8 {
        self._serializedBytes.append(contentsOf: bytes)
    }

    @inlinable
    package mutating func _appendNode<E: Swift.Error>(
        identifier: ISO.`8824`.`1`.Identifier,
        constructed: Bool,
        _ contentWriter: (inout Self) throws(E) -> Void
    ) throws(E) {

        let nodeStart = self._serializedBytes.count
        self._serializedBytes.writeIdentifier(identifier, constructed: constructed)
        let lengthIndex = self._serializedBytes.count
        self._serializedBytes.append(0)

        try contentWriter(&self)

        guard lengthIndex < self._serializedBytes.count else {
            self._serializedBytes = Array(self._serializedBytes.prefix(nodeStart))
            self._serializedBytes.writeIdentifier(identifier, constructed: constructed)
            self._serializedBytes.append(0)
            return
        }

        let contentStart = lengthIndex + 1
        let contentLength = self._serializedBytes.distance(from: contentStart, to: self._serializedBytes.endIndex)
        guard contentLength > 0x7F else {
            self._serializedBytes[lengthIndex] = UInt8(truncatingIfNeeded: contentLength)
            return
        }

        let lengthBytes = ISO.`8824`.`1`.Integer.Bytes(contentLength)
        self._serializedBytes[lengthIndex] = 0x80 | UInt8(truncatingIfNeeded: lengthBytes.count)
        self._serializedBytes.insert(contentsOf: lengthBytes, at: contentStart)
    }
}

extension ISO.`8825`.`1`.DER.Serializer: Swift.Equatable {}
extension ISO.`8825`.`1`.DER.Serializer: Swift.Hashable {}
