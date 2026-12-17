// ==== deutschland-krankenversichertennummer
function validateCompact(s: string): ErrorKind | null {
    // Only digits and upper-case letters may appear (else Characters).
    if (!isUpperAlnum(s)) return "Characters";
    // Always ten characters (else Length).
    if (s.length !== 10) return "Length";
    // Layout: position 1 a letter, positions 2-9 the serial, position 10 the check digit.
    // A letter elsewhere or a digit in front is Structure.
    if (!isUpper(s.slice(0, 1)) || !isDigits(s.slice(1))) return "Structure";
    // The letter's place in the alphabet, 1 (A) to 26 (Z).
    const position = s.charCodeAt(0) - 65 + 1;
    // Write that place as two digits (A becomes 0 1, Z becomes 2 6) ...
    const digits = [Math.floor(position / 10), position % 10];
    // ... followed by the eight serial digits, giving the ten digits that are checked.
    digits.push(...digitsOf(s.slice(1, 9)));
    // Multiply the ten digits by 1, 2, 1, 2, ... and add the digits of each product (so a
    // doubled 7 = 14 contributes 1 + 4 = 5), as in the Luhn scheme.
    let sum = 0;
    digits.forEach((n, i) => {
        const product = n * (i % 2 === 0 ? 1 : 2);
        sum += Math.floor(product / 10) + (product % 10);
    });
    // The last digit of the sum is the check digit in position 10 (else Checksum).
    return sum % 10 === s.charCodeAt(9) - 48 ? null : "Checksum";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("0123456780")).toEqual({ valid: false, error: "Structure" });
});
