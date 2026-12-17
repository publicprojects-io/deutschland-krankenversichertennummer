// ==== deutschland-krankenversichertennummer
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits and upper-case letters may appear (else Characters).
    if (!self::isUpperAlnum($s)) {
        return ErrorKind::Characters;
    }
    // Always ten characters (else Length).
    if (strlen($s) !== 10) {
        return ErrorKind::Length;
    }
    // Layout: position 1 a letter, positions 2-9 the serial, position 10 the check digit.
    // A letter elsewhere or a digit in front is Structure.
    if (!self::isUpper($s[0]) || !self::isDigits(substr($s, 1))) {
        return ErrorKind::Structure;
    }
    // The letter's place in the alphabet, 1 (A) to 26 (Z).
    $position = ord($s[0]) - 0x41 + 1;
    // Write that place as two digits (A becomes 0 1, Z becomes 2 6) ...
    $digits = [intdiv($position, 10), $position % 10];
    // ... followed by the eight serial digits, giving the ten digits that are checked.
    $digits = array_merge($digits, self::digitsOf(substr($s, 1, 8)));
    // Multiply the ten digits by 1, 2, 1, 2, ... and add the digits of each product (so a
    // doubled 7 = 14 contributes 1 + 4 = 5), as in the Luhn scheme.
    $sum = 0;
    foreach ($digits as $i => $n) {
        $product = $n * ($i % 2 === 0 ? 1 : 2);
        $sum += intdiv($product, 10) + $product % 10;
    }
    // The last digit of the sum is the check digit in position 10 (else Checksum).
    return $sum % 10 === ord($s[9]) - 0x30 ? null : ErrorKind::Checksum;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('0123456780', ErrorKind::Structure);
}
