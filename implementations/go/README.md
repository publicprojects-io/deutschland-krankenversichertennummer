# deutschland-krankenversichertennummer-with-go

Validate the **Health Insurance Number (KVNR)** of **Germany** — Krankenversichertennummer (KVNR) (Deutschland) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`deutschland-krankenversichertennummer`](https://github.com/publicprojects-io/deutschland-krankenversichertennummer/tree/main/implementations/rust): same rules, same results.

## Introduction

Lifelong federal health-insurance identifier: one random uppercase letter followed by eight random digits and a Luhn check digit, carried on the electronic health card (elektronische Gesundheitskarte, eGK).

**Where to find it:** German electronic health insurance card (eGK), insurer correspondence, and prescriptions.

| | |
|---|---|
| Country | Germany (Deutschland), ISO 3166 code `DE` |
| Identifier | Health Insurance Number (KVNR) |
| Native name | Krankenversichertennummer (KVNR) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/deutschland-krankenversichertennummer/implementations/go
```

The module needs Go 1.22 or later. Import it as `deutschland_krankenversichertennummer "github.com/publicprojects-io/deutschland-krankenversichertennummer/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
deutschland_krankenversichertennummer.Validate("A123456780") // nil
deutschland_krankenversichertennummer.IsValid("A123456780") // true

// A malformed value fails with the rule it broke.
errors.Is(deutschland_krankenversichertennummer.Validate("§123456780"), deutschland_krankenversichertennummer.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	deutschland_krankenversichertennummer "github.com/publicprojects-io/deutschland-krankenversichertennummer/implementations/go"
)

func main() {
	typed := "A123456780"
	if err := deutschland_krankenversichertennummer.Validate(typed); err == nil {
		// Accept the value.
		fmt.Println("accepted")
	}
	// Output:
	// accepted
}
```

### 2. Tell the user what is wrong

```go
package main

import (
	"errors"
	"fmt"

	deutschland_krankenversichertennummer "github.com/publicprojects-io/deutschland-krankenversichertennummer/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, deutschland_krankenversichertennummer.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, deutschland_krankenversichertennummer.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, deutschland_krankenversichertennummer.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, deutschland_krankenversichertennummer.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, deutschland_krankenversichertennummer.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(deutschland_krankenversichertennummer.Validate("§123456780")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	deutschland_krankenversichertennummer "github.com/publicprojects-io/deutschland-krankenversichertennummer/implementations/go"
)

func main() {
	id, err := deutschland_krankenversichertennummer.Parse("A123456780")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// A123456780
	// stored 10 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	deutschland_krankenversichertennummer "github.com/publicprojects-io/deutschland-krankenversichertennummer/implementations/go"
)

func main() {
	fmt.Println(deutschland_krankenversichertennummer.Compact("A123456780"))
	// Output:
	// A123456780
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	deutschland_krankenversichertennummer "github.com/publicprojects-io/deutschland-krankenversichertennummer/implementations/go"
)

func main() {
	inputs := []string{"A123456780", "§123456780", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if deutschland_krankenversichertennummer.IsValid(value) {
			accepted = append(accepted, value)
		} else {
			problems++
		}
	}
	fmt.Println(len(accepted), problems)
	// Output:
	// 1 2
}
```

### 6. Catch an invalid value

```go
package main

import (
	"errors"
	"fmt"

	deutschland_krankenversichertennummer "github.com/publicprojects-io/deutschland-krankenversichertennummer/implementations/go"
)

func main() {
	_, err := deutschland_krankenversichertennummer.Parse("§123456780")
	var kind deutschland_krankenversichertennummer.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == deutschland_krankenversichertennummer.Characters)
	fmt.Println(err)
	// Output:
	// true true
	// characters that cannot appear in this identifier
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `A123456780` | `nil` |
| `A123456781` | `deutschland_krankenversichertennummer.Checksum` |
| `A12345678` | `deutschland_krankenversichertennummer.Length` |
| `0123456780` | `deutschland_krankenversichertennummer.Structure` |
| `§123456780` | `deutschland_krankenversichertennummer.Characters` |

## Format

a random capital letter followed by eight random digits and a Luhn check digit.

## Validation rules

An upper-case letter, eight digits and a check digit. The letter is read as its two-digit place in the alphabet (A is 01), the ten digits are multiplied by 1 2 1 2 ..., each product's digits are added, and the sum modulo 10 is the check digit.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§123456780` |
| `Length` | too few or too many characters once separators are removed | `A12345678` |
| `Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0123456780` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `A123456781` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `DeutschlandKrankenversichertennummer` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
| `ErrorKind` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`; implements `error`, so `errors.Is` and `errors.As` work. |

Every exported function is total over strings: none panics. Full documentation is in the Go doc comments (`go doc`).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the Go doc comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** `go vet` clean; byte-level ASCII tests, as the Rust crate's.
- **Same as Rust.** Results match the Rust crate `deutschland-krankenversichertennummer` for every input.

## Privacy and security

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. This package never logs, stores or transmits anything, and its errors carry no part
of the input.

## Limitations

- A valid value is well formed, not necessarily issued, current or belonging to the person who
  presents it. Only the issuing authority can confirm that.
- Only published rules are applied. The check digit is verified.
- Rules follow the scheme as documented in the references below; issuing practice can change.

## Development

```sh
go test ./...   # unit tests, worked examples and the README examples
go vet ./...
```

## References

- [Krankenversichertennummer](https://de.wikipedia.org/wiki/Krankenversichertennummer)
- [Specification](spec/index.md)
- Lily Design System `deutschland-krankenversichertennummer-input` and `deutschland-krankenversichertennummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
