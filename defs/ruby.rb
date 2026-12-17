# ==== deutschland-krankenversichertennummer
def validate_compact(s)
  # Only digits and upper-case letters may appear (else Characters).
  return :characters unless is_upper_alnum(s)
  # Always ten characters (else Length).
  return :length if s.length != 10
  # Layout: position 1 a letter, positions 2-9 the serial, position 10 the check digit.
  # A letter elsewhere or a digit in front is Structure.
  return :structure if !(s[0] >= "A" && s[0] <= "Z") || !is_digits(s[1..])

  # The letter's place in the alphabet, 1 (A) to 26 (Z).
  position = s[0].ord - 65 + 1
  # Write that place as two digits (A becomes 0 1, Z becomes 2 6) ...
  # ... followed by the eight serial digits, giving the ten digits that are checked.
  digits = [position / 10, position % 10] + digits_of(s[1...9])
  # Multiply the ten digits by 1, 2, 1, 2, ... and add the digits of each product (so a
  # doubled 7 = 14 contributes 1 + 4 = 5), as in the Luhn scheme.
  sum = digits.each_with_index.sum do |n, i|
    product = n * (i.even? ? 1 : 2)
    (product / 10) + (product % 10)
  end
  # The last digit of the sum is the check digit in position 10 (else Checksum).
  sum % 10 == s[9].ord - 48 ? nil : :checksum
end
# TESTS
def test_covers_worked_cases
  assert_kind "0123456780", :structure
end
