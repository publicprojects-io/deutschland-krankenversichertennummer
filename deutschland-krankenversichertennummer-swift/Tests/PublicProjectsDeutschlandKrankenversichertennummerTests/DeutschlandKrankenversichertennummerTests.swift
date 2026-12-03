import Foundation
import XCTest
import PublicProjectsDeutschlandKrankenversichertennummer

final class DeutschlandKrankenversichertennummerTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("A123456780", nil),
        ("A123456781", .checksum),
        ("A12345678", .length),
        ("0123456780", .structure),
        ("§123456780", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(DeutschlandKrankenversichertennummer.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("A123456780", nil)
        XCTAssertTrue(DeutschlandKrankenversichertennummer.isValid("A123456780"))
        let id = try DeutschlandKrankenversichertennummer.parse("A123456780")
        sameBytes(id.value, DeutschlandKrankenversichertennummer.compact("A123456780"))
        sameBytes(id.value, "A123456780")
        sameBytes(id.description, id.value)
        XCTAssertEqual(DeutschlandKrankenversichertennummer("A123456780"), id)
        XCTAssertEqual(DeutschlandKrankenversichertennummer(id.description), id)
        XCTAssertEqual(try DeutschlandKrankenversichertennummer.parse(DeutschlandKrankenversichertennummer.compact("A123456780")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try DeutschlandKrankenversichertennummer.parse(DeutschlandKrankenversichertennummer.compact("A123456780"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"A123456780\"]")
        XCTAssertEqual(try JSONDecoder().decode([DeutschlandKrankenversichertennummer].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([DeutschlandKrankenversichertennummer].self, from: Data("[\"§123456780\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(DeutschlandKrankenversichertennummer.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(DeutschlandKrankenversichertennummer(value) == nil, want != nil)
            do {
                let id = try DeutschlandKrankenversichertennummer.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, DeutschlandKrankenversichertennummer.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = DeutschlandKrankenversichertennummer.compact(value)
            sameBytes(DeutschlandKrankenversichertennummer.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("A123456780".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = DeutschlandKrankenversichertennummer.validate(value)
                _ = DeutschlandKrankenversichertennummer.compact(value)
                _ = DeutschlandKrankenversichertennummer(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = DeutschlandKrankenversichertennummer.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = DeutschlandKrankenversichertennummer.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = DeutschlandKrankenversichertennummer.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = DeutschlandKrankenversichertennummer.validate("§123456780")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testCoversWorkedCases() {
        expect("0123456780", .structure)
    }
}
