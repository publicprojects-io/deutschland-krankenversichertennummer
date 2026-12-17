# Spec: Health Insurance Number (KVNR) (Germany) — C++

- **Package**: `deutschland-krankenversichertennummer-with-cpp`
- **Source**: [`include/publicprojects/deutschland_krankenversichertennummer.hpp`](../include/publicprojects/deutschland_krankenversichertennummer.hpp)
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

### `std::string compact(std::string_view value)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; never throws except std::bad_alloc.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `A123456780` | `A123456780` |

## Contract

### `std::optional<error_kind> validate(std::string_view value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: An upper-case letter, eight digits and a check digit. The letter is read as its two-digit place in the alphabet (A is 01), the ten digits are multiplied by 1 2 1 2 ..., each product's digits are added, and the sum modulo 10 is the check digit.
- The rules are tried in this order and the first broken is returned:

1. `error_kind::characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `error_kind::length`: too few or too many characters once separators are removed.
3. `error_kind::structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `error_kind::checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `std::nullopt` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `std::nullopt`, `Err(Error::K)` ↔ `error_kind::k`).

- `validate` returns either `std::nullopt` or one `error_kind`.
- `is_valid(x)` is true exactly when `validate(x)` is `std::nullopt`.
- `identifier::parse(x)` throws `identifier_error` with `kind()` `e` exactly when `validate(x)` returns `e`; otherwise it returns an `identifier` holding `compact(x)`. `identifier::try_parse(x)` returns `std::nullopt` instead of throwing.
- `identifier::value()` is the compact form; two values compare equal when their compact forms are equal, and order as their compact forms do.
- `describe(k)` and `identifier_error::what()` give the fixed description of the kind, never any part of the input.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `error_kind::characters` | `characters that cannot appear in this identifier` | yes |
| `error_kind::length` | `the wrong number of characters` | yes |
| `error_kind::checksum` | `the check digit or check letter does not match` | yes |
| `error_kind::date` | `an embedded date that is not a real calendar date` | no |
| `error_kind::structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `A123456780` | `std::nullopt` |
| `A123456781` | `error_kind::checksum` |
| `A12345678` | `error_kind::length` |
| `0123456780` | `error_kind::structure` |
| `§123456780` | `error_kind::characters` |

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
2. the code in `include/publicprojects/deutschland_krankenversichertennummer.hpp`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Krankenversichertennummer](https://de.wikipedia.org/wiki/Krankenversichertennummer)
- Lily Design System `deutschland-krankenversichertennummer-input` and `deutschland-krankenversichertennummer-view` component documentation.
