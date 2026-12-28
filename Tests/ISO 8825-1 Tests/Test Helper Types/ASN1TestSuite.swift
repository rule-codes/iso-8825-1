import Foundation
import ISO_8824_1
import ISO_8825_1

#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif

enum ASN1TestSuite {
    static let commit = "758616ed6e462525429e71b1410cd7b00785488f"

    struct Case: Decodable, Sendable {
        let id: String
        let specification: String
        let value: String?
        let ber: String?
        let der: String?
    }

    enum Rule: String, Sendable {
        case basic = "BER"
        case distinguished = "DER"
    }

    static let implicit: [String: [UInt: ISO.`8824`.`1`.Identifier]] = [
        "test00003": [0: .boolean, 1: .integer],
        "test00005": [1: .boolean, 2: .integer],
        "test00006": [0: .boolean, 1: .integer],
        "test00201": [0: .integer],
        "test00202": [0: .integer],
        "test00203": [0: .integer],
    ]

    static func fetch() async throws -> [Case] {
        guard var address = URL(string: "https://raw.githubusercontent.com/6d7a/asn1-test-suite") else { throw URLError(.badURL) }
        address.append(path: commit)
        address.append(path: "asn1-test-suite.json")
        let (data, response) = try await URLSession.shared.data(from: address)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw URLError(.badServerResponse) }
        return try JSONDecoder().decode([Case].self, from: data)
    }

    static func bytes(hexadecimal: String) -> [UInt8] {
        var digits = hexadecimal[...]
        var bytes: [UInt8] = []
        while let byte = UInt8(digits.prefix(2), radix: 16) {
            bytes.append(byte)
            digits = digits.dropFirst(2)
        }
        return bytes
    }

    static func differences(of test: Case, under rule: Rule, encoding: [UInt8], canonical: [UInt8]) -> [String] {
        do throws(ISO.`8824`.`1`.Error) {
            let node =
                switch rule {
                case .basic: try ISO.`8825`.`1`.BER.parse(encoding)
                case .distinguished: try ISO.`8825`.`1`.DER.parse(encoding)
                }
            var reading = Reading(rule: rule, implicit: implicit[test.id] ?? [:])
            var serializer = ISO.`8825`.`1`.DER.Serializer()
            try reading.read(node, into: &serializer)

            var differences = reading.unread.sorted().map { "no type for universal \($0)" }
            if serializer.serializedBytes != canonical {
                differences.append("writes other bytes")
            }
            if reading.unread.isEmpty {
                var expected = literals(of: test)
                var read = reading.literals
                if node.identifier == .set {
                    expected.sort()
                    read.sort()
                }
                if read != expected {
                    differences.append("reads \(read.joined(separator: " ")) for \(expected.joined(separator: " "))")
                }
            }
            return differences
        } catch {
            return ["refused"]
        }
    }

    static func literals(of test: Case) -> [String] {
        guard let value = test.value, let assignment = value.range(of: "::=") else { return [] }
        let token = /"[^"]*"|'[0-9A-F]*'[BH]|-?[0-9]+|[A-Za-z][A-Za-z0-9\-]*/
        return value[assignment.upperBound...].matches(of: token).compactMap { match in
            literal(String(match.output), in: test.specification)
        }
    }

    static func literal(_ token: String, in specification: String) -> String? {
        if token.hasPrefix("'") {
            let digits = token.dropFirst().dropLast(2)
            if token.hasSuffix("B") {
                return quoted(bits: String(digits))
            }
            return quoted(bits: digits.compactMap(\.hexDigitValue).map { binary($0, width: 4) }.joined())
        }
        if let time = token.wholeMatch(of: /"([0-9]{10,14})Z"/) {
            return "\"\(time.output.1)\(String(repeating: "0", count: 14 - time.output.1.count))Z\""
        }
        if token.hasPrefix("\"") || Int(token) != nil || ["TRUE", "FALSE", "NULL"].contains(token) {
            return token
        }
        return number(named: token, in: specification)
    }

    static func number(named name: String, in specification: String) -> String? {
        guard let start = specification.range(of: " \(name)(") else { return nil }
        let number = specification[start.upperBound...].prefix { $0 != ")" }
        return Int(number).map { String($0) }
    }

    static func binary(_ number: Int, width: Int) -> String {
        let digits = String(number, radix: 2)
        return String(repeating: "0", count: width - digits.count) + digits
    }

    static func quoted(bits: String) -> String {
        "'\(bits)'B"
    }
}

extension ASN1TestSuite {
    struct Reading {
        let rule: Rule
        let implicit: [UInt: ISO.`8824`.`1`.Identifier]
        var literals: [String] = []
        var unread: Set<UInt> = []
    }
}

extension ASN1TestSuite.Reading {
    mutating func read(
        _ node: ISO.`8825`.`1`.Node,
        into serializer: inout ISO.`8825`.`1`.DER.Serializer
    ) throws(ISO.`8824`.`1`.Error) {
        switch node.content {
        case .constructed(let nodes):
            if node.identifier == .set {
                let members =
                    switch rule {
                    case .basic: try ISO.`8825`.`1`.BER.set(of: Int.self, identifier: .set, rootNode: node)
                    case .distinguished: try ISO.`8825`.`1`.DER.set(of: Int.self, identifier: .set, rootNode: node)
                    }
                literals += members.map { String($0) }
                try serializer.serializeSetOf(members)
            } else {
                try serializer.appendConstructedNode(identifier: node.identifier) { (serializer: inout ISO.`8825`.`1`.DER.Serializer) throws(ISO.`8824`.`1`.Error) in
                    for child in nodes {
                        try read(child, into: &serializer)
                    }
                }
            }

        case .primitive:
            let universal = node.identifier.tagClass == .universal
            try read(node, as: universal ? node.identifier : implicit[node.identifier.tagNumber], into: &serializer)
        }
    }

    mutating func read(
        _ node: ISO.`8825`.`1`.Node,
        as type: ISO.`8824`.`1`.Identifier?,
        into serializer: inout ISO.`8825`.`1`.DER.Serializer
    ) throws(ISO.`8824`.`1`.Error) {
        switch type {
        case .boolean?:
            let value = try value(Bool.self, node, into: &serializer)
            literals.append(value ? "TRUE" : "FALSE")

        case .integer?, .enumerated?:
            let value = try value(Int.self, node, into: &serializer)
            literals.append(String(value))

        case .null?:
            _ = try value(ISO.`8824`.`1`.Null.self, node, into: &serializer)
            literals.append("NULL")

        case .bitString?:
            let value = try value(ISO.`8824`.`1`.BitString.self, node, into: &serializer)
            let bits = value.bytes.map { ASN1TestSuite.binary(Int($0), width: 8) }.joined()
            literals.append(ASN1TestSuite.quoted(bits: String(bits.dropLast(Int(clamping: value.paddingBits)))))

        case .octetString?:
            let value = try value(ISO.`8824`.`1`.OctetString.self, node, into: &serializer)
            literals.append(ASN1TestSuite.quoted(bits: value.bytes.map { ASN1TestSuite.binary(Int($0), width: 8) }.joined()))

        case .utf8String?:
            let value = try value(ISO.`8824`.`1`.UTF8String.self, node, into: &serializer)
            literals.append("\"\(String(decoding: value.bytes, as: UTF8.self))\"")

        case .visibleString?:
            let value = try value(ISO.`8824`.`1`.VisibleString.self, node, into: &serializer)
            literals.append("\"\(String(decoding: value.bytes, as: UTF8.self))\"")

        case .generalizedTime?:
            let value = try value(ISO.`8824`.`1`.GeneralizedTime.self, node, into: &serializer)
            let fields = [value.month, value.day, value.hours, value.minutes, value.seconds].map { $0 < 10 ? "0\($0)" : "\($0)" }
            literals.append("\"\(value.year)\(fields.joined())Z\"")

        default:
            unread.insert(node.identifier.tagNumber)
            serializer.serialize(node)
        }
    }

    func value<T: ISO.`8825`.`1`.BER.ImplicitlyTaggable & ISO.`8825`.`1`.DER.ImplicitlyTaggable>(
        _ type: T.Type,
        _ node: ISO.`8825`.`1`.Node,
        into serializer: inout ISO.`8825`.`1`.DER.Serializer
    ) throws(ISO.`8824`.`1`.Error) -> T where T.ASN1Failure == ISO.`8824`.`1`.Error {
        let value =
            switch rule {
            case .basic: try T(berEncoded: node, withIdentifier: node.identifier)
            case .distinguished: try T(derEncoded: node, withIdentifier: node.identifier)
            }
        try value.serialize(into: &serializer, withIdentifier: node.identifier)
        return value
    }
}
