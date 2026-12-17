// ==== deutschland-krankenversichertennummer
// EXAMPLE: "A123456780"
/// An upper-case letter, eight digits and a check digit. The letter is read as its two-digit
/// place in the alphabet (A is 01), the ten digits are multiplied by 1 2 1 2 ..., each
/// product's digits are added, and the sum modulo 10 is the check digit.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits and upper-case letters may appear (else Characters).
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // Always ten characters (else Length).
    if s.len() != 10 {
        return Err(E::Length);
    }
    let b = s.as_bytes();
    // Layout: position 1 a letter, positions 2-9 the serial, position 10 the check digit.
    // A letter elsewhere or a digit in front is Structure.
    if !b[0].is_ascii_uppercase() || !is_digits(&s[1..]) {
        return Err(E::Structure);
    }
    // The letter's place in the alphabet, 1 (A) to 26 (Z).
    let position = u32::from(b[0] - b'A' + 1);
    // Write that place as two digits (A becomes 0 1, Z becomes 2 6) ...
    let mut digits = vec![position / 10, position % 10];
    // ... followed by the eight serial digits, giving the ten digits that are checked.
    digits.extend(digits_of(&s[1..9]));
    // Multiply the ten digits by 1, 2, 1, 2, ... and add the digits of each product (so a
    // doubled 7 = 14 contributes 1 + 4 = 5), as in the Luhn scheme.
    let sum: u32 = digits
        .iter()
        .enumerate()
        .map(|(i, n)| {
            let product = n * if i % 2 == 0 { 1 } else { 2 };
            product / 10 + product % 10
        })
        .sum();
    // The last digit of the sum is the check digit in position 10 (else Checksum).
    if sum % 10 == u32::from(b[9] - b'0') { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("0123456780"), Err(E::Structure));
}
