// ==== deutschland-krankenversichertennummer
private fun validateCompact(s: String): ErrorKind? {
    // Only digits and upper-case letters may appear (else CHARACTERS).
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS
    }
    // Always ten characters (else LENGTH).
    if (s.length != 10) {
        return ErrorKind.LENGTH
    }
    // Layout: position 1 a letter, positions 2-9 the serial, position 10 the check digit.
    // A letter elsewhere or a digit in front is STRUCTURE.
    if (!isUpper(s.substring(0, 1)) || !isDigits(s.substring(1))) {
        return ErrorKind.STRUCTURE
    }
    // The letter's place in the alphabet, 1 (A) to 26 (Z).
    val position = s[0] - 'A' + 1
    // Write that place as two digits (A becomes 0 1, Z becomes 2 6) ...
    val digits = IntArray(10)
    digits[0] = position / 10
    digits[1] = position % 10
    // ... followed by the eight serial digits, giving the ten digits that are checked.
    digitsOf(s.substring(1, 9)).copyInto(digits, 2)
    // Multiply the ten digits by 1, 2, 1, 2, ... and add the digits of each product (so a
    // doubled 7 = 14 contributes 1 + 4 = 5), as in the Luhn scheme.
    var sum = 0
    for (i in digits.indices) {
        val product = digits[i] * (if (i % 2 == 0) 1 else 2)
        sum += product / 10 + product % 10
    }
    // The last digit of the sum is the check digit in position 10 (else CHECKSUM).
    return if (sum % 10 == s[9] - '0') null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("0123456780", ErrorKind.STRUCTURE)
}
