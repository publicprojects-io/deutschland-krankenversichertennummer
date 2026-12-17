// ==== deutschland-krankenversichertennummer
private static E? ValidateCompact(string s)
{
    // Only digits and upper-case letters may appear (else Characters).
    if (!IsUpperAlnum(s))
    {
        return E.Characters;
    }
    // Always ten characters (else Length).
    if (s.Length != 10)
    {
        return E.Length;
    }
    // Layout: position 1 a letter, positions 2-9 the serial, position 10 the check digit.
    // A letter elsewhere or a digit in front is Structure.
    if (s[0] is < 'A' or > 'Z' || !IsDigits(s[1..]))
    {
        return E.Structure;
    }
    // The letter's place in the alphabet, 1 (A) to 26 (Z).
    var position = s[0] - 'A' + 1;
    // Write that place as two digits (A becomes 0 1, Z becomes 2 6) ...
    var digits = new int[10];
    digits[0] = position / 10;
    digits[1] = position % 10;
    // ... followed by the eight serial digits, giving the ten digits that are checked.
    DigitsOf(s[1..9]).CopyTo(digits, 2);
    // Multiply the ten digits by 1, 2, 1, 2, ... and add the digits of each product (so a
    // doubled 7 = 14 contributes 1 + 4 = 5), as in the Luhn scheme.
    var sum = 0;
    for (var i = 0; i < digits.Length; i++)
    {
        var product = digits[i] * (i % 2 == 0 ? 1 : 2);
        sum += product / 10 + product % 10;
    }
    // The last digit of the sum is the check digit in position 10 (else Checksum).
    return sum % 10 == s[9] - '0' ? null : E.Checksum;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Structure, Id.Validate("0123456780"));
}
