// ==== deutschland-krankenversichertennummer
static E validate_compact(const char *s, size_t n) {
    // Only digits and upper-case letters may appear (else Characters).
    if (!is_upper_alnum(s, n)) {
        return E_CHARACTERS;
    }
    // Always ten characters (else Length).
    if (n != 10) {
        return E_LENGTH;
    }
    // Layout: position 1 a letter, positions 2-9 the serial, position 10 the check digit.
    // A letter elsewhere or a digit in front is Structure.
    if (!is_upper_letter(s[0]) || !is_digits(s + 1, n - 1)) {
        return E_STRUCTURE;
    }
    // The letter's place in the alphabet, 1 (A) to 26 (Z).
    uint32_t position = (uint32_t)((unsigned char)s[0] - 'A' + 1);
    // Write that place as two digits (A becomes 0 1, Z becomes 2 6) ...
    uint32_t digits[10];
    digits[0] = position / 10;
    digits[1] = position % 10;
    // ... followed by the eight serial digits, giving the ten digits that are checked.
    digits_of(s + 1, 8, digits + 2);
    // Multiply the ten digits by 1, 2, 1, 2, ... and add the digits of each product (so a
    // doubled 7 = 14 contributes 1 + 4 = 5), as in the Luhn scheme.
    uint32_t sum = 0;
    for (size_t i = 0; i < 10; i++) {
        uint32_t product = digits[i] * (i % 2 == 0 ? 1u : 2u);
        sum += product / 10 + product % 10;
    }
    // The last digit of the sum is the check digit in position 10 (else Checksum).
    return sum % 10 == (uint32_t)((unsigned char)s[9] - '0') ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("0123456780", E_STRUCTURE);
}
