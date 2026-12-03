# Spec: Health Insurance Number (KVNR) (Germany) — C

- **Package**: `deutschland-krankenversichertennummer-with-c`
- **Source**: [`src/deutschland_krankenversichertennummer.c`](../src/deutschland_krankenversichertennummer.c)
- **Status**: implemented
- **Twin**: the Rust crate `deutschland-krankenversichertennummer`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `deutschland-krankenversichertennummer` components and validator; [Krankenversichertennummer](https://de.wikipedia.org/wiki/Krankenversichertennummer)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Germany (Deutschland) |
| ISO 3166 code | `DE` |
| Identifier | Health Insurance Number (KVNR) |
| Native name | Krankenversichertennummer (KVNR) |
| Check digit | yes |

Lifelong federal health-insurance identifier: one random uppercase letter followed by eight random digits and a Luhn check digit, carried on the electronic health card (elektronische Gesundheitskarte, eGK).

Where a person finds it: German electronic health insurance card (eGK), insurer correspondence, and prescriptions.

## Format

a random capital letter followed by eight random digits and a Luhn check digit.

## Normalization

### `size_t deutschland_krankenversichertennummer_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `A123456780` | `A123456780` |

## Contract

### `deutschland_krankenversichertennummer_result deutschland_krankenversichertennummer_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: An upper-case letter, eight digits and a check digit. The letter is read as its two-digit place in the alphabet (A is 01), the ten digits are multiplied by 1 2 1 2 ..., each product's digits are added, and the sum modulo 10 is the check digit.
- The rules are tried in this order and the first broken is returned:

1. `DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_LENGTH`: too few or too many characters once separators are removed.
3. `DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_STRUCTURE`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_OK`, `Err(Error::K)` ↔ `DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_K`).

- `deutschland_krankenversichertennummer_validate` returns `DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_OK` (zero) or exactly one of the five error kinds; `NULL` gives `DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_CHARACTERS`.
- `deutschland_krankenversichertennummer_is_valid(x)` is true exactly when `deutschland_krankenversichertennummer_validate(x)` is `DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_OK`.
- `deutschland_krankenversichertennummer_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `deutschland_krankenversichertennummer_parse(x, &v)` returns what `deutschland_krankenversichertennummer_validate(x)` returns; on `DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `deutschland_krankenversichertennummer_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_LENGTH` | `the wrong number of characters` | yes |
| `DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_CHECKSUM` | `the check digit or check letter does not match` | yes |
| `DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_DATE` | `an embedded date that is not a real calendar date` | no |
| `DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_STRUCTURE` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `A123456780` | `DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_OK` |
| `A123456781` | `DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_CHECKSUM` |
| `A12345678` | `DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_LENGTH` |
| `0123456780` | `DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_STRUCTURE` |
| `§123456780` | `DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_CHARACTERS` |

## Invariants

- Pure: no I/O, no global state, no locale; the same input always gives the same result.
- Total: no string makes validation fail with anything other than an error kind, including empty
  strings, multi-byte characters at any position and strings of any length.
- No runtime dependencies, no code shared with other packages.
- Errors never echo the input.

## Out of scope

- Whether the identifier was issued, is current, or belongs to a particular person.
- Formatting an identifier for display with separators.
- Other identifiers issued by the same authority with a different shape.

## Change workflow

A change to a rule, a signature or an error condition updates, together and in the same change:

1. this file, and the Rust twin's spec;
2. the code in `src/deutschland_krankenversichertennummer.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Krankenversichertennummer](https://de.wikipedia.org/wiki/Krankenversichertennummer)
- Lily Design System `deutschland-krankenversichertennummer-input` and `deutschland-krankenversichertennummer-view` component documentation.
