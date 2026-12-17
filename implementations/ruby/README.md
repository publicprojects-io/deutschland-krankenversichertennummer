# deutschland-krankenversichertennummer-with-ruby

Validate the **Health Insurance Number (KVNR)** of **Germany** — Krankenversichertennummer (KVNR) (Deutschland) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`deutschland-krankenversichertennummer`](https://github.com/publicprojects-io/deutschland-krankenversichertennummer/tree/main/implementations/rust): same rules, same results.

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
gem install publicprojects-deutschland-krankenversichertennummer
```

Or in a Gemfile:

```ruby
gem "publicprojects-deutschland-krankenversichertennummer"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/deutschland_krankenversichertennummer"`; everything lives in the module `PublicProjects::DeutschlandKrankenversichertennummer`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/deutschland_krankenversichertennummer"

# A well-formed value passes.
PublicProjects::DeutschlandKrankenversichertennummer.validate("A123456780") # => nil
PublicProjects::DeutschlandKrankenversichertennummer.valid?("A123456780") # => true

# A malformed value fails with the rule it broke.
PublicProjects::DeutschlandKrankenversichertennummer.validate("§123456780") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/deutschland_krankenversichertennummer"

typed = "A123456780"
PublicProjects::DeutschlandKrankenversichertennummer.validate(typed) # => nil
PublicProjects::DeutschlandKrankenversichertennummer.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/deutschland_krankenversichertennummer"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::DeutschlandKrankenversichertennummer.validate("§123456780")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/deutschland_krankenversichertennummer"

number = PublicProjects::DeutschlandKrankenversichertennummer::Identifier.parse("A123456780")
number.value # => "A123456780"
number.to_s # => "A123456780"
"stored #{number.value.length} characters" # => "stored 10 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/deutschland_krankenversichertennummer"

PublicProjects::DeutschlandKrankenversichertennummer.compact("A123456780") # => "A123456780"
```

### 5. Check many values at once

```ruby
require "publicprojects/deutschland_krankenversichertennummer"

inputs = ["A123456780", "§123456780", ""]
inputs.select { |value| PublicProjects::DeutschlandKrankenversichertennummer.valid?(value) } # => ["A123456780"]
inputs.count { |value| PublicProjects::DeutschlandKrankenversichertennummer.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/deutschland_krankenversichertennummer"

error =
  begin
    PublicProjects::DeutschlandKrankenversichertennummer::Identifier.parse("§123456780")
  rescue PublicProjects::DeutschlandKrankenversichertennummer::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::DeutschlandKrankenversichertennummer.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::DeutschlandKrankenversichertennummer::Identifier.try_parse("§123456780") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `A123456780` | `nil` |
| `A123456781` | `:checksum` |
| `A12345678` | `:length` |
| `0123456780` | `:structure` |
| `§123456780` | `:characters` |

## Format

a random capital letter followed by eight random digits and a Luhn check digit.

## Validation rules

An upper-case letter, eight digits and a check digit. The letter is read as its two-digit place in the alphabet (A is 01), the ten digits are multiplied by 1 2 1 2 ..., each product's digits are added, and the sum modulo 10 is the check digit.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§123456780` |
| `:length` | too few or too many characters once separators are removed | `A12345678` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0123456780` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `A123456781` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::DeutschlandKrankenversichertennummer.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::DeutschlandKrankenversichertennummer.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::DeutschlandKrankenversichertennummer.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::DeutschlandKrankenversichertennummer.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::DeutschlandKrankenversichertennummer::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::DeutschlandKrankenversichertennummer::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::DeutschlandKrankenversichertennummer::KINDS` | The five error kinds, in order. |

A value that is not a `String` is a programming error, not invalid data: every function raises `TypeError` for it. Input is read as UTF-8: a string in another encoding is converted, and invalid bytes never raise (they are reported as `:characters` like any other character outside the scheme). Full documentation is in the YARD comments (`yard doc`).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the YARD documentation comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Warning-free under `ruby -w`; frozen string literals; ASCII-only character tests (explicit ranges such as `[0-9]`, never `[[:digit:]]`, which accepts other scripts), as the Rust crate's byte tests.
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
rake test               # unit tests, worked examples and the README examples
ruby -wc lib/**/*.rb     # syntax and warnings
gem build *.gemspec
```

## References

- [Krankenversichertennummer](https://de.wikipedia.org/wiki/Krankenversichertennummer)
- [Specification](spec/index.md)
- Lily Design System `deutschland-krankenversichertennummer-input` and `deutschland-krankenversichertennummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
