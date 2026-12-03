# Health Insurance Number (KVNR) (Germany)

Validate the **Health Insurance Number (KVNR)** of **Germany** — Krankenversichertennummer (KVNR) (Deutschland) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Germany (Deutschland), ISO 3166 code `DE` |
| Identifier | Health Insurance Number (KVNR) |
| Native name | Krankenversichertennummer (KVNR) |
| Example | `A123456780` (compact form `A123456780`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Checksum` |

Lifelong federal health-insurance identifier: one random uppercase letter followed by eight random digits and a Luhn check digit, carried on the electronic health card (elektronische Gesundheitskarte, eGK).

**Where to find it:** German electronic health insurance card (eGK), insurer correspondence, and prescriptions.

## Format and validation rules

**Format:** a random capital letter followed by eight random digits and a Luhn check digit.

**Rules:** An upper-case letter, eight digits and a check digit. The letter is read as its two-digit place in the alphabet (A is 01), the ten digits are multiplied by 1 2 1 2 ..., each product's digits are added, and the sum modulo 10 is the check digit.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/deutschland-krankenversichertennummer-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/deutschland-krankenversichertennummer-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/deutschland-krankenversichertennummer-with-specifications/test-vectors.json)
- [Krankenversichertennummer](https://de.wikipedia.org/wiki/Krankenversichertennummer)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`deutschland-krankenversichertennummer-c`](deutschland-krankenversichertennummer-c/) | [README](deutschland-krankenversichertennummer-c/README.md) | [spec](deutschland-krankenversichertennummer-c/spec/index.md) |
| C++ | [`deutschland-krankenversichertennummer-cpp`](deutschland-krankenversichertennummer-cpp/) | [README](deutschland-krankenversichertennummer-cpp/README.md) | [spec](deutschland-krankenversichertennummer-cpp/spec/index.md) |
| C# | [`deutschland-krankenversichertennummer-csharp`](deutschland-krankenversichertennummer-csharp/) | [README](deutschland-krankenversichertennummer-csharp/README.md) | [spec](deutschland-krankenversichertennummer-csharp/spec/index.md) |
| Elixir | [`deutschland-krankenversichertennummer-elixir`](deutschland-krankenversichertennummer-elixir/) | [README](deutschland-krankenversichertennummer-elixir/README.md) | [spec](deutschland-krankenversichertennummer-elixir/spec/index.md) |
| Go | [`deutschland-krankenversichertennummer-go`](deutschland-krankenversichertennummer-go/) | [README](deutschland-krankenversichertennummer-go/README.md) | [spec](deutschland-krankenversichertennummer-go/spec/index.md) |
| Java | [`deutschland-krankenversichertennummer-java`](deutschland-krankenversichertennummer-java/) | [README](deutschland-krankenversichertennummer-java/README.md) | [spec](deutschland-krankenversichertennummer-java/spec/index.md) |
| JavaScript | [`deutschland-krankenversichertennummer-javascript`](deutschland-krankenversichertennummer-javascript/) | [README](deutschland-krankenversichertennummer-javascript/README.md) | [spec](deutschland-krankenversichertennummer-javascript/spec/index.md) |
| Kotlin | [`deutschland-krankenversichertennummer-kotlin`](deutschland-krankenversichertennummer-kotlin/) | [README](deutschland-krankenversichertennummer-kotlin/README.md) | [spec](deutschland-krankenversichertennummer-kotlin/spec/index.md) |
| PHP | [`deutschland-krankenversichertennummer-php`](deutschland-krankenversichertennummer-php/) | [README](deutschland-krankenversichertennummer-php/README.md) | [spec](deutschland-krankenversichertennummer-php/spec/index.md) |
| Python | [`deutschland-krankenversichertennummer-python`](deutschland-krankenversichertennummer-python/) | [README](deutschland-krankenversichertennummer-python/README.md) | [spec](deutschland-krankenversichertennummer-python/spec/index.md) |
| Ruby | [`deutschland-krankenversichertennummer-ruby`](deutschland-krankenversichertennummer-ruby/) | [README](deutschland-krankenversichertennummer-ruby/README.md) | [spec](deutschland-krankenversichertennummer-ruby/spec/index.md) |
| Rust | [`deutschland-krankenversichertennummer-rust`](deutschland-krankenversichertennummer-rust/) | [README](deutschland-krankenversichertennummer-rust/README.md) | [spec](deutschland-krankenversichertennummer-rust/spec/index.md) |
| Swift | [`deutschland-krankenversichertennummer-swift`](deutschland-krankenversichertennummer-swift/) | [README](deutschland-krankenversichertennummer-swift/README.md) | [spec](deutschland-krankenversichertennummer-swift/spec/index.md) |
| TypeScript | [`deutschland-krankenversichertennummer-typescript`](deutschland-krankenversichertennummer-typescript/) | [README](deutschland-krankenversichertennummer-typescript/README.md) | [spec](deutschland-krankenversichertennummer-typescript/spec/index.md) |
| Zig | [`deutschland-krankenversichertennummer-zig`](deutschland-krankenversichertennummer-zig/) | [README](deutschland-krankenversichertennummer-zig/README.md) | [spec](deutschland-krankenversichertennummer-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
