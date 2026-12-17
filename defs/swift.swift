// ==== deutschland-krankenversichertennummer
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Only digits and upper-case letters may appear (else Characters).
    if !isUpperAlnum(s) {
        return .characters
    }
    // Always ten characters (else Length).
    if s.count != 10 {
        return .length
    }
    let b = s
    // Layout: position 1 a letter, positions 2-9 the serial, position 10 the check digit.
    // A letter elsewhere or a digit in front is Structure.
    if !(b[0] >= UInt8(ascii: "A") && b[0] <= UInt8(ascii: "Z")) || !isDigits(s[1...]) {
        return .structure
    }
    // The letter's place in the alphabet, 1 (A) to 26 (Z).
    let position = Int(b[0]) - 65 + 1
    // Write that place as two digits (A becomes 0 1, Z becomes 2 6) ...
    var digits = [position / 10, position % 10]
    // ... followed by the eight serial digits, giving the ten digits that are checked.
    digits += digitsOf(s[1..<9])
    // Multiply the ten digits by 1, 2, 1, 2, ... and add the digits of each product (so a
    // doubled 7 = 14 contributes 1 + 4 = 5), as in the Luhn scheme.
    var sum = 0
    for (i, n) in digits.enumerated() {
        let product = n * (i % 2 == 0 ? 1 : 2)
        sum += product / 10 + product % 10
    }
    // The last digit of the sum is the check digit in position 10 (else Checksum).
    return sum % 10 == Int(b[9]) - 48 ? nil : .checksum
}
// TESTS
func testCoversWorkedCases() {
    expect("0123456780", .structure)
}
