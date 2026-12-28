import ISO_8825_1
import Standard_Library_Extensions_Test_Support
import Testing

@Suite
struct `ISO.8825.1.Conformance Tests` {
    struct Difference: Sendable {
        let differs: [String]
        let reason: String

        init(_ differs: [String], because reason: String) {
            (self.differs, self.reason) = (differs, reason)
        }
    }

    static let noReal = "No REAL type exists, so the value is kept as its content bytes and not read."
    static let wrongInteger = "The suite declares the value 2 and encodes 0."
    static let wrongErrorCode = "The suite declares the error code 1 and encodes 2, the code that takes an INTEGER."

    static let differing: [String: Difference] = [
        "test00036 BER": Difference(["reads 0 for 2"], because: wrongInteger),
        "test00036 DER": Difference(["reads 0 for 2"], because: wrongInteger),
        "test00037 BER": Difference(["no type for universal 9", "writes other bytes"], because: noReal),
        "test00037 DER": Difference(["no type for universal 9"], because: noReal),
        "test00038 BER": Difference(["no type for universal 9"], because: noReal),
        "test00038 DER": Difference(["no type for universal 9"], because: noReal),
        "test00039 BER": Difference(["no type for universal 9"], because: noReal),
        "test00039 DER": Difference(["no type for universal 9"], because: noReal),
        "test00040 BER": Difference(["no type for universal 9"], because: noReal),
        "test00040 DER": Difference(["no type for universal 9"], because: noReal),
        "test00052 BER": Difference(["refused"], because: "The time has no seconds; the reader reads GeneralizedTime only with hours, minutes and seconds, in BER too."),
        "test00203 BER": Difference(["reads 2 4 for 1 4"], because: wrongErrorCode),
        "test00203 DER": Difference(["reads 2 4 for 1 4"], because: wrongErrorCode),
    ]

    @Test(.hang)
    func `the reader differs from the public suite only where recorded`() async throws {
        let tests = try await ASN1TestSuite.fetch()
        var observed: [String: [String]] = [:]
        var encodings = 0
        var inapplicable: [String] = []

        for test in tests {
            guard let ber = test.ber, let der = test.der else {
                inapplicable.append(test.id)
                continue
            }
            let canonical = ASN1TestSuite.bytes(hexadecimal: der)
            for (rule, hexadecimal) in [(ASN1TestSuite.Rule.basic, ber), (.distinguished, der)] {
                encodings += 1
                let encoding = ASN1TestSuite.bytes(hexadecimal: hexadecimal)
                let differences = ASN1TestSuite.differences(of: test, under: rule, encoding: encoding, canonical: canonical)
                if !differences.isEmpty {
                    observed["\(test.id) \(rule.rawValue)"] = differences
                }
            }
        }

        #expect(encodings == 102)
        #expect(inapplicable == ["test00001", "test00002"])
        #expect(observed == Self.differing.mapValues(\.differs))
    }
}
