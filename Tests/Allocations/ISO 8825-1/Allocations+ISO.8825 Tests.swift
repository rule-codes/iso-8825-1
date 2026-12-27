#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import ISO_8824_1
    import ISO_8825_1
    import Testing

    extension Allocations {
        static let boolean: [UInt8] = [0x01, 0x01, 0xFF]
        static let commonName: ISO.`8824`.`1`.ObjectIdentifier = [2, 5, 4, 3]
        static let integers: [UInt8] = [0x31, 0x09, 0x02, 0x01, 0x01, 0x02, 0x01, 0x02, 0x02, 0x01, 0x03]
        static let segments: [UInt8] = [0x24, 0x06, 0x04, 0x01, 0x41, 0x04, 0x01, 0x42]

        // CEILING: The serializer keeps the bytes it writes in one array.
        @Test
        func `ISO.8824.1.ObjectIdentifier.serialize(into:withIdentifier:) holds its bytes`() {
            Self.record("ISO.`8824`.`1`.ObjectIdentifier.serialize(into:withIdentifier:)", expected: 1) {
                var serializer = ISO.`8825`.`1`.DER.Serializer()
                do {
                    try Self.commonName.serialize(into: &serializer, withIdentifier: .objectIdentifier)
                } catch {}
                Benchmark.consume(serializer)
            }
        }

        // CEILING: The parser keeps the nodes it reads in one array, which the node it returns refers to.
        @Test
        func `ISO.8825.1.BER.parse(_:) makes the node list`() {
            Self.record("ISO.`8825`.`1`.BER.parse(_:)", expected: 1) {
                do {
                    Benchmark.consume(try ISO.`8825`.`1`.BER.parse(Self.boolean))
                } catch {}
            }
        }

        // CEILING: The parser keeps the nodes it reads in one array, which the node it returns refers to.
        @Test
        func `ISO.8825.1.DER.parse(_:) makes the node list`() {
            Self.record("ISO.`8825`.`1`.DER.parse(_:)", expected: 1) {
                do {
                    Benchmark.consume(try ISO.`8825`.`1`.DER.parse(Self.boolean))
                } catch {}
            }
        }

        // CEILING: Parsing the bytes makes the parser's node list.
        @Test
        func `ISO.8825.1.BER.ImplicitlyTaggable.init(berEncoded:withIdentifier:) parses once`() {
            Self.record("ISO.`8825`.`1`.BER.ImplicitlyTaggable.init(berEncoded:withIdentifier:)", expected: 1) {
                do {
                    Benchmark.consume(try Bool(berEncoded: Self.boolean))
                } catch {}
            }
        }

        // CEILING: Parsing the bytes makes the parser's node list.
        @Test
        func `ISO.8825.1.DER.ImplicitlyTaggable.init(derEncoded:withIdentifier:) parses once`() {
            Self.record("ISO.`8825`.`1`.DER.ImplicitlyTaggable.init(derEncoded:withIdentifier:)", expected: 1) {
                do {
                    Benchmark.consume(try Bool(derEncoded: Self.boolean))
                } catch {}
            }
        }

        // CEILING: The value keeps its DER bytes in one array.
        @Test
        func `ISO.8825.1.Any.init(erasing:) keeps the encoding`() {
            Self.record("ISO.`8825`.`1`.`Any`.init(erasing:)", expected: 1) {
                do {
                    Benchmark.consume(try ISO.`8825`.`1`.`Any`(erasing: true))
                } catch {}
            }
        }

        // CEILING: The value keeps its DER bytes in one array.
        @Test
        func `ISO.8825.1.Any.init(erasing:withIdentifier:) keeps the encoding`() {
            Self.record("ISO.`8825`.`1`.`Any`.init(erasing:withIdentifier:)", expected: 1) {
                do {
                    Benchmark.consume(try ISO.`8825`.`1`.`Any`(erasing: true, withIdentifier: .boolean))
                } catch {}
            }
        }

        // CEILING: The serializer keeps the bytes it writes in one array.
        @Test
        func `ISO.8825.1.DER.Serializer.serialize(_:explicitlyTaggedWithIdentifier:) holds its bytes`() {
            Self.record("ISO.`8825`.`1`.DER.Serializer.serialize(_:explicitlyTaggedWithIdentifier:)", expected: 1) {
                var serializer = ISO.`8825`.`1`.DER.Serializer()
                do {
                    try serializer.serialize(true, explicitlyTaggedWithIdentifier: .sequence)
                } catch {}
                Benchmark.consume(serializer)
            }
        }

        // CEILING: The serializer keeps the bytes it writes in one array.
        @Test
        func `ISO.8825.1.DER.Serializer.serialize(_:explicitlyTaggedWithTagNumber:tagClass:) holds its bytes`() {
            Self.record("ISO.`8825`.`1`.DER.Serializer.serialize(_:explicitlyTaggedWithTagNumber:tagClass:)", expected: 1) {
                var serializer = ISO.`8825`.`1`.DER.Serializer()
                do {
                    try serializer.serialize(true, explicitlyTaggedWithTagNumber: 0, tagClass: .contextSpecific)
                } catch {}
                Benchmark.consume(serializer)
            }
        }

        // CEILING: The result is one array, which grows once from its first two elements.
        @Test
        func `ISO.8825.1.DER.set(of:identifier:rootNode:) makes its result`() throws {
            let node = try ISO.`8825`.`1`.BER.parse(Self.integers)
            Self.record("ISO.`8825`.`1`.DER.set(of:identifier:rootNode:)", expected: 2) {
                do {
                    Benchmark.consume(try ISO.`8825`.`1`.DER.set(of: Int.self, identifier: .set, rootNode: node))
                } catch {}
            }
        }

        // CEILING: The result is one array, which grows once from its first two elements.
        @Test
        func `ISO.8825.1.BER.set(of:identifier:rootNode:) makes its result`() throws {
            let node = try ISO.`8825`.`1`.BER.parse(Self.integers)
            Self.record("ISO.`8825`.`1`.BER.set(of:identifier:rootNode:)", expected: 2) {
                do {
                    Benchmark.consume(try ISO.`8825`.`1`.BER.set(of: Int.self, identifier: .set, rootNode: node))
                } catch {}
            }
        }

        // CEILING: The segments are joined in one array.
        @Test
        func `ISO.8824.1.OctetString.init(berEncoded:withIdentifier:) joins its segments`() throws {
            let node = try ISO.`8825`.`1`.BER.parse(Self.segments)
            Self.record("ISO.`8824`.`1`.OctetString.init(berEncoded:withIdentifier:)", expected: 1) {
                do {
                    Benchmark.consume(try ISO.`8824`.`1`.OctetString(berEncoded: node, withIdentifier: .octetString))
                } catch {}
            }
        }

        @Test
        func `ISO.8824.1.ObjectIdentifier.init(derEncoded:withIdentifier:) keeps the bytes it reads`() throws {
            let node = try ISO.`8825`.`1`.BER.parse([0x06, 0x03, 0x55, 0x04, 0x03] as [UInt8])
            Self.record("ISO.`8824`.`1`.ObjectIdentifier.init(derEncoded:withIdentifier:)", expected: 0) {
                do {
                    Benchmark.consume(try ISO.`8824`.`1`.ObjectIdentifier(derEncoded: node, withIdentifier: .objectIdentifier))
                } catch {}
            }
        }

        @Test
        func `Bool.init(derEncoded:withIdentifier:) allocates nothing`() throws {
            let node = try ISO.`8825`.`1`.BER.parse(Self.boolean)
            Self.record("Bool.init(derEncoded:withIdentifier:)", expected: 0) {
                do {
                    Benchmark.consume(try Bool(derEncoded: node, withIdentifier: .boolean))
                } catch {}
            }
        }

        @Test
        func `ISO.8825.1.Integer.Representable.init(derEncoded:withIdentifier:) allocates nothing`() throws {
            let node = try ISO.`8825`.`1`.BER.parse([0x02, 0x01, 0x07] as [UInt8])
            Self.record("ISO.`8825`.`1`.Integer.Representable.init(derEncoded:withIdentifier:)", expected: 0) {
                do {
                    Benchmark.consume(try Int(derEncoded: node, withIdentifier: .integer))
                } catch {}
            }
        }

        @Test
        func `Bool.init(berEncoded:withIdentifier:) allocates nothing`() throws {
            let node = try ISO.`8825`.`1`.BER.parse(Self.boolean)
            Self.record("Bool.init(berEncoded:withIdentifier:)", expected: 0) {
                do {
                    Benchmark.consume(try Bool(berEncoded: node, withIdentifier: .boolean))
                } catch {}
            }
        }

        @Test
        func `ISO.8825.1.Integer.Representable.init(berEncoded:withIdentifier:) allocates nothing`() throws {
            let node = try ISO.`8825`.`1`.BER.parse([0x02, 0x01, 0x07] as [UInt8])
            Self.record("ISO.`8825`.`1`.Integer.Representable.init(berEncoded:withIdentifier:)", expected: 0) {
                do {
                    Benchmark.consume(try Int(berEncoded: node, withIdentifier: .integer))
                } catch {}
            }
        }

        // CEILING: The elements are written to one array, their places to a second, and the serializer keeps a third.
        @Test
        func `ISO.8825.1.DER.Serializer.serializeSetOf(_:identifier:) sorts the encodings of its elements`() throws {
            Self.record("ISO.`8825`.`1`.DER.Serializer.serializeSetOf(_:identifier:)", expected: 3) {
                var serializer = ISO.`8825`.`1`.DER.Serializer()
                do {
                    try serializer.serializeSetOf(CollectionOfOne(7))
                } catch {}
                Benchmark.consume(serializer)
            }
        }

        // CEILING: The serializer keeps the bytes it writes in one array, which grows once while the digits are appended.
        @Test
        func `ISO.8824.1.UTCTime.serialize(into:withIdentifier:) holds its bytes`() throws {
            let time = try ISO.`8824`.`1`.UTCTime(year: 2026, month: 12, day: 27, hours: 1, minutes: 2, seconds: 3)
            Self.record("ISO.`8824`.`1`.UTCTime.serialize(into:withIdentifier:)", expected: 2) {
                var serializer = ISO.`8825`.`1`.DER.Serializer()
                do {
                    try time.serialize(into: &serializer, withIdentifier: .utcTime)
                } catch {}
                Benchmark.consume(serializer)
            }
        }

        // CEILING: The serializer keeps the bytes it writes in one array, which grows once while the digits are appended.
        @Test
        func `ISO.8824.1.GeneralizedTime.serialize(into:withIdentifier:) holds its bytes`() throws {
            let time = try ISO.`8824`.`1`.GeneralizedTime(
                year: 2026,
                month: 12,
                day: 27,
                hours: 1,
                minutes: 2,
                seconds: 3,
                fractionalSeconds: 0
            )
            Self.record("ISO.`8824`.`1`.GeneralizedTime.serialize(into:withIdentifier:)", expected: 2) {
                var serializer = ISO.`8825`.`1`.DER.Serializer()
                do {
                    try time.serialize(into: &serializer, withIdentifier: .generalizedTime)
                } catch {}
                Benchmark.consume(serializer)
            }
        }
    }
#endif
