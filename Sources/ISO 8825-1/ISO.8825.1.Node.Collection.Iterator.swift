public import ISO_8824_1

extension ISO.`8825`.`1`.Node.Collection {
    public struct Iterator: Sendable {
        @usableFromInline
        var _nodes: ArraySlice<ISO.`8825`.`1`.TLV>

        @inlinable
        init(nodes: ArraySlice<ISO.`8825`.`1`.TLV>) {
            self._nodes = nodes
        }
    }
}

extension ISO.`8825`.`1`.Node.Collection.Iterator: IteratorProtocol {
    @inlinable
    public mutating func next() -> ISO.`8825`.`1`.Node? {
        guard let nextNode = self._nodes.popFirst() else {
            return nil
        }

        guard nextNode.isConstructed else {
            return ISO.`8825`.`1`.Node(
                identifier: nextNode.identifier,
                content: .primitive(nextNode.dataBytes),
                encodedBytes: nextNode.encodedBytes
            )
        }

        let nodeCollection = self._nodes.prefix { $0.depth > nextNode.depth }
        self._nodes = self._nodes.dropFirst(nodeCollection.count)
        return ISO.`8825`.`1`.Node(
            identifier: nextNode.identifier,
            content: .constructed(.init(nodes: nodeCollection)),
            encodedBytes: nextNode.encodedBytes
        )
    }
}

extension ISO.`8825`.`1`.Node.Collection.Iterator: Swift.Equatable {}
extension ISO.`8825`.`1`.Node.Collection.Iterator: Swift.Hashable {}
