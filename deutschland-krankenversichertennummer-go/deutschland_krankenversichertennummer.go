// Package deutschland_krankenversichertennummer validates the Health Insurance Number (KVNR) of
// Germany (Krankenversichertennummer (KVNR)).
//
// Lifelong federal health-insurance identifier: one random uppercase letter followed by eight
// random digits and a Luhn check digit, carried on the electronic health card (elektronische
// Gesundheitskarte, eGK).
//
// An upper-case letter, eight digits and a check digit. The letter is read as its two-digit place
// in the alphabet (A is 01), the ten digits are multiplied by 1 2 1 2 ..., each product's digits
// are added, and the sum modulo 10 is the check digit.
//
// The rules are tried in order and the first one broken is reported:
//
//   - Characters: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
//   - Length: too few or too many characters once separators are removed.
//   - Structure: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
//   - Checksum: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
//
// Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
// that passes is well formed; it does not prove that the identifier was issued.
//
// This module is the Go twin of the Rust crate deutschland-krankenversichertennummer: same rules,
// same error kinds, same worked examples. The contract is in spec/index.md.
package deutschland_krankenversichertennummer

// ErrorKind is why an identifier failed validation: which rule it broke. It implements error,
// and its message never contains any part of the input, so it is safe to log. The kinds are the
// same in every identifier module of this family, and match the Rust crates' Error variants.
type ErrorKind int

// none is the internal "no rule broken" result of the validator; Validate turns it into nil.
const none ErrorKind = -1

const (
	// Characters: Characters that cannot appear in this identifier. For this identifier: a character
	// outside the identifier's alphabet, such as a letter where only digits belong, a lower-case
	// letter, or a symbol.
	Characters ErrorKind = iota

	// Length: The wrong number of characters. For this identifier: too few or too many characters once
	// separators are removed.
	Length

	// Checksum: The check digit or check letter does not match. For this identifier: the check digit
	// or check letter does not match the rest of the number, which usually means a typing mistake.
	Checksum

	// Date: An embedded date of birth that is not a real calendar date. Never reported by this
	// identifier; it exists so that every identifier package has the same error kinds.
	Date

	// Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
	// impossible serial). For this identifier: a rule of the scheme is broken, such as an unassigned
	// prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
	Structure
)

// Error returns a short lower-case description of the rule, the same text as the Rust crate's
// Display. It never contains any part of the input.
func (k ErrorKind) Error() string {
	switch k {
	case Characters:
		return "characters that cannot appear in this identifier"
	case Length:
		return "the wrong number of characters"
	case Checksum:
		return "the check digit or check letter does not match"
	case Date:
		return "an embedded date that is not a real calendar date"
	case Structure:
		return "a structural rule of the scheme is broken"
	}
	return "unknown error kind"
}

// String returns the kind's name, such as "Checksum".
func (k ErrorKind) String() string {
	switch k {
	case Characters:
		return "Characters"
	case Length:
		return "Length"
	case Checksum:
		return "Checksum"
	case Date:
		return "Date"
	case Structure:
		return "Structure"
	}
	return "ErrorKind(?)"
}

// Validate validates a Health Insurance Number (KVNR) (Germany). The value is first reduced to its
// Compact form; the rules then run in order and the first one broken is returned as an ErrorKind.
// It returns nil when every rule passes. A passing value is well formed; it is not proof that the
// identifier was issued.
func Validate(value string) error {
	// Separators are removed first, then the identifier's own rules run on what remains.
	if k := validateCompact(compactUnchecked(value)); k != none {
		return k
	}
	return nil
}

// IsValid reports whether Validate accepts the identifier.
func IsValid(value string) bool {
	return Validate(value) == nil
}

// Compact returns the form that is validated and stored. The identifier with its separators (space,
// dot, dash, slash) removed; nothing else is touched. It never fails: validation, not
// normalization, decides whether a value is acceptable. Applying it twice gives the same result as
// applying it once.
func Compact(value string) string {
	return compactUnchecked(value)
}

// DeutschlandKrankenversichertennummer is a Health Insurance Number (KVNR) (Germany) that has
// passed Validate, held in its Compact form. Make one with Parse; two spellings of one identifier
// give equal values. The zero value holds an empty string and was never validated.
type DeutschlandKrankenversichertennummer struct {
	value string
}

// Parse validates the identifier and keeps its Compact form. The error, when not nil, is the
// ErrorKind of the first rule broken.
func Parse(value string) (DeutschlandKrankenversichertennummer, error) {
	normalized := compactUnchecked(value)
	if k := validateCompact(normalized); k != none {
		return DeutschlandKrankenversichertennummer{}, k
	}
	return DeutschlandKrankenversichertennummer{value: normalized}, nil
}

// String returns the Compact form, without separators.
func (id DeutschlandKrankenversichertennummer) String() string {
	return id.value
}

// MarshalText returns the Compact form, so encoding/json writes the identifier as a string.
func (id DeutschlandKrankenversichertennummer) MarshalText() ([]byte, error) {
	return []byte(id.value), nil
}

// UnmarshalText validates the text as Parse does.
func (id *DeutschlandKrankenversichertennummer) UnmarshalText(text []byte) error {
	parsed, err := Parse(string(text))
	if err != nil {
		return err
	}
	*id = parsed
	return nil
}

// ---------------------------------------------------------------------------------------------
// The validator. It receives the compact form and applies the scheme's rules in order,
// returning the first rule broken, or none when every rule passes. It returns exactly what the
// Rust crate's validator returns for the same input.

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

// compactUnchecked removes separators; see Compact.
func compactUnchecked(value string) string {
	return stripSeparators(value)
}

// ---------------------------------------------------------------------------------------------
// Private helpers. Each identifier module carries its own copy of the helpers it uses, so the
// modules share no code and have no dependencies.

// stripSeparators returns the identifier with its separators (space, dot, dash, slash)
// removed; nothing else is touched.
func stripSeparators(value string) string {
	out := make([]byte, 0, len(value))
	for i := 0; i < len(value); i++ {
		switch value[i] {
		case ' ', '.', '-', '/':
		default:
			out = append(out, value[i])
		}
	}
	return string(out)
}

// isDigits reports whether s is non-empty and every byte is an ASCII digit.
func isDigits(s string) bool {
	if len(s) == 0 {
		return false
	}
	for i := 0; i < len(s); i++ {
		if s[i] < '0' || s[i] > '9' {
			return false
		}
	}
	return true
}

// isUpperAlnum reports whether s is non-empty and every byte is an ASCII digit or upper-case
// letter.
func isUpperAlnum(s string) bool {
	if len(s) == 0 {
		return false
	}
	for i := 0; i < len(s); i++ {
		c := s[i]
		if !((c >= '0' && c <= '9') || (c >= 'A' && c <= 'Z')) {
			return false
		}
	}
	return true
}

// digitsOf returns the value of each byte of an all-digit string.
func digitsOf(s string) []int {
	digits := make([]int, len(s))
	for i := 0; i < len(s); i++ {
		digits[i] = int(s[i]) - '0'
	}
	return digits
}
