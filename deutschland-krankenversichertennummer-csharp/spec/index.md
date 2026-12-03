# Spec: Health Insurance Number (KVNR) (Germany) — C#

- **Package**: `PublicProjects.DeutschlandKrankenversichertennummer`
- **Source**: [`src/PublicProjects.DeutschlandKrankenversichertennummer/DeutschlandKrankenversichertennummer.cs`](../src/PublicProjects.DeutschlandKrankenversichertennummer/DeutschlandKrankenversichertennummer.cs)
- **Status**: implemented
- **Twin**: the Rust crate `deutschland-krankenversichertennummer`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `deutschland-krankenversichertennummer` components and validator; [Krankenversichertennummer](https://de.wikipedia.org/wiki/Krankenversichertennummer)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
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

### `DeutschlandKrankenversichertennummer.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `A123456780` | `A123456780` |

## Contract

### `DeutschlandKrankenversichertennummer.Validate(string value) : DeutschlandKrankenversichertennummerError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: An upper-case letter, eight digits and a check digit. The letter is read as its two-digit place in the alphabet (A is 01), the ten digits are multiplied by 1 2 1 2 ..., each product's digits are added, and the sum modulo 10 is the check digit.
- The rules are tried in this order and the first broken is returned:

1. `DeutschlandKrankenversichertennummerError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `DeutschlandKrankenversichertennummerError.Length`: too few or too many characters once separators are removed.
3. `DeutschlandKrankenversichertennummerError.Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `DeutschlandKrankenversichertennummerError.Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `DeutschlandKrankenversichertennummerError.K`).

- `DeutschlandKrankenversichertennummer.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `DeutschlandKrankenversichertennummer.Parse(x)` throws `DeutschlandKrankenversichertennummerException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `DeutschlandKrankenversichertennummer.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `DeutschlandKrankenversichertennummerError.Characters` | `characters that cannot appear in this identifier` | yes |
| `DeutschlandKrankenversichertennummerError.Length` | `the wrong number of characters` | yes |
| `DeutschlandKrankenversichertennummerError.Checksum` | `the check digit or check letter does not match` | yes |
| `DeutschlandKrankenversichertennummerError.Date` | `an embedded date that is not a real calendar date` | no |
| `DeutschlandKrankenversichertennummerError.Structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `A123456780` | `null` |
| `A123456781` | `DeutschlandKrankenversichertennummerError.Checksum` |
| `A12345678` | `DeutschlandKrankenversichertennummerError.Length` |
| `0123456780` | `DeutschlandKrankenversichertennummerError.Structure` |
| `§123456780` | `DeutschlandKrankenversichertennummerError.Characters` |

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
2. the code in `src/PublicProjects.DeutschlandKrankenversichertennummer/DeutschlandKrankenversichertennummer.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [Krankenversichertennummer](https://de.wikipedia.org/wiki/Krankenversichertennummer)
- Lily Design System `deutschland-krankenversichertennummer-input` and `deutschland-krankenversichertennummer-view` component documentation.
