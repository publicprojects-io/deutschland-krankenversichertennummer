// ==== deutschland-krankenversichertennummer
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits and upper-case letters may appear (else Characters).
    if (!is_upper_alnum(s)) {
        return error_kind::characters;
    }
    // Always ten characters (else Length).
    if (s.size() != 10) {
        return error_kind::length;
    }
    // Layout: position 1 a letter, positions 2-9 the serial, position 10 the check digit.
    // A letter elsewhere or a digit in front is Structure.
    if (!is_ascii_upper(s[0]) || !is_digits(s.substr(1))) {
        return error_kind::structure;
    }
    // The letter's place in the alphabet, 1 (A) to 26 (Z).
    const long long position = static_cast<long long>(s[0]) - 'A' + 1;
    // Write that place as two digits (A becomes 0 1, Z becomes 2 6) ...
    std::vector<long long> digits = {position / 10, position % 10};
    // ... followed by the eight serial digits, giving the ten digits that are checked.
    for (long long n : digits_of(s.substr(1, 8))) {
        digits.push_back(n);
    }
    // Multiply the ten digits by 1, 2, 1, 2, ... and add the digits of each product (so a
    // doubled 7 = 14 contributes 1 + 4 = 5), as in the Luhn scheme.
    long long sum = 0;
    for (std::size_t i = 0; i < digits.size(); ++i) {
        const long long product = digits[i] * (i % 2 == 0 ? 1 : 2);
        sum += product / 10 + product % 10;
    }
    // The last digit of the sum is the check digit in position 10 (else Checksum).
    if (sum % 10 == digit_value(s[9])) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_covers_worked_cases() {
    expect("0123456780", error_kind::structure);
}
