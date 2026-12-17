// ==== deutschland-krankenversichertennummer
func validateCompact(s string) ErrorKind {
	// Only digits and upper-case letters may appear (else Characters).
	if !isUpperAlnum(s) {
		return Characters
	}
	// Always ten characters (else Length).
	if len(s) != 10 {
		return Length
	}
	// Layout: position 1 a letter, positions 2-9 the serial, position 10 the check digit.
	// A letter elsewhere or a digit in front is Structure.
	if !(s[0] >= 'A' && s[0] <= 'Z') || !isDigits(s[1:]) {
		return Structure
	}
	// The letter's place in the alphabet, 1 (A) to 26 (Z).
	position := int(s[0]-'A') + 1
	// Write that place as two digits (A becomes 0 1, Z becomes 2 6) ...
	digits := []int{position / 10, position % 10}
	// ... followed by the eight serial digits, giving the ten digits that are checked.
	digits = append(digits, digitsOf(s[1:9])...)
	// Multiply the ten digits by 1, 2, 1, 2, ... and add the digits of each product (so a
	// doubled 7 = 14 contributes 1 + 4 = 5), as in the Luhn scheme.
	sum := 0
	for i, n := range digits {
		product := n
		if i%2 == 1 {
			product = n * 2
		}
		sum += product/10 + product%10
	}
	// The last digit of the sum is the check digit in position 10 (else Checksum).
	if sum%10 == int(s[9]-'0') {
		return none
	}
	return Checksum
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "0123456780", Structure)
}
