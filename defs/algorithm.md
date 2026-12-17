## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters.** `is_upper_alnum(s)` must hold (non-empty, only ASCII digits and upper-case
   letters), else report `Characters`.
2. **Length.** `len(s)` must be 10, else report `Length` (`s` is ASCII after step 1).
3. **Structure.** `s[0]` must be an upper-case letter and `s[1..10]` all digits (`is_digits`),
   else report `Structure`.
4. **Check digit.** `position = s[0] - 'A' + 1` (1 to 26). The ten digits checked are
   `position div 10`, `position mod 10`, then `digits_of(s[1..9])`. Multiply them by 1, 2, 1,
   2, ... (weight 1 at even index, 2 at odd index) and add the digit sum of each product
   (`product div 10 + product mod 10`). `sum mod 10` must equal the digit `s[9]`, else report
   `Checksum`.
5. Accept.

## Pseudocode

```text
function validate_compact(s):
    if not is_upper_alnum(s):
        report Characters                                      # Characters
    if len(s) != 10:
        report Length                                          # Length
    if s[0] not in "A".."Z" or not is_digits(s[1..]):
        report Structure                                       # Structure
    position = s[0] - 'A' + 1
    digits = [position div 10, position mod 10] + digits_of(s[1..9])
    sum = 0
    for i in 0..10:
        product = digits[i] * (1 if i mod 2 == 0 else 2)
        sum = sum + product div 10 + product mod 10
    if sum mod 10 != s[9] - '0':
        report Checksum                                        # Checksum
    accept
```

## Notes

- The letter is read as two digits: `A` is 0 1, `J` is 1 0, `Z` is 2 6.
- Lower-case letters and non-ASCII characters fail step 1 and are `Characters`.
