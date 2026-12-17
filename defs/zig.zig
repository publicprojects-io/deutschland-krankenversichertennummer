// ==== deutschland-krankenversichertennummer
/// The longest compact form a valid value can have.
const max_compact_length: usize = 10;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits and upper-case letters may appear (else Characters).
    if (!isUpperAlnum(s)) return .characters;
    // Always ten characters (else Length).
    if (s.len != 10) return .length;
    // Layout: position 1 a letter, positions 2-9 the serial, position 10 the check digit.
    // A letter elsewhere or a digit in front is Structure.
    if (!isAsciiUpper(s[0]) or !isDigits(s[1..])) return .structure;
    // The letter's place in the alphabet, 1 (A) to 26 (Z).
    const position: i64 = s[0] - 'A' + 1;
    // Write that place as two digits (A becomes 0 1, Z becomes 2 6) ...
    var digits: [10]i64 = undefined;
    digits[0] = @divTrunc(position, 10);
    digits[1] = @mod(position, 10);
    // ... followed by the eight serial digits, giving the ten digits that are checked.
    _ = digitsOf(s[1..9], digits[2..]);
    // Multiply the ten digits by 1, 2, 1, 2, ... and add the digits of each product (so a
    // doubled 7 = 14 contributes 1 + 4 = 5), as in the Luhn scheme.
    var sum: i64 = 0;
    for (digits, 0..) |n, i| {
        const product = n * @as(i64, if (i % 2 == 0) 1 else 2);
        sum += @divTrunc(product, 10) + @mod(product, 10);
    }
    // The last digit of the sum is the check digit in position 10 (else Checksum).
    if (@mod(sum, 10) == digitValue(s[9])) return null;
    return .checksum;
}
// TESTS
test "covers_worked_cases" {
    try expect("0123456780", .structure);
}
