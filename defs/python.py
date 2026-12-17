# ==== deutschland-krankenversichertennummer
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits and upper-case letters may appear (else Characters).
    if not _is_upper_alnum(s):
        return ErrorKind.CHARACTERS
    # Always ten characters (else Length).
    if len(s) != 10:
        return ErrorKind.LENGTH
    # Layout: position 1 a letter, positions 2-9 the serial, position 10 the check digit.
    # A letter elsewhere or a digit in front is Structure.
    if not "A" <= s[0] <= "Z" or not _is_digits(s[1:]):
        return ErrorKind.STRUCTURE
    # The letter's place in the alphabet, 1 (A) to 26 (Z).
    position = ord(s[0]) - 65 + 1
    # Write that place as two digits (A becomes 0 1, Z becomes 2 6) ...
    digits = [position // 10, position % 10]
    # ... followed by the eight serial digits, giving the ten digits that are checked.
    digits.extend(_digits_of(s[1:9]))
    # Multiply the ten digits by 1, 2, 1, 2, ... and add the digits of each product (so a
    # doubled 7 = 14 contributes 1 + 4 = 5), as in the Luhn scheme.
    total = 0
    for i, n in enumerate(digits):
        product = n * (1 if i % 2 == 0 else 2)
        total += product // 10 + product % 10
    # The last digit of the sum is the check digit in position 10 (else Checksum).
    return None if total % 10 == ord(s[9]) - 48 else ErrorKind.CHECKSUM
# TESTS
def test_covers_worked_cases() -> None:
    expect("0123456780", ErrorKind.STRUCTURE)
