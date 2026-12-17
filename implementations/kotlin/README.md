# deutschland-krankenversichertennummer-with-kotlin

Validate the **Health Insurance Number (KVNR)** of **Germany** — Krankenversichertennummer (KVNR) (Deutschland) — in Kotlin.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Kotlin twin of the Rust crate [`deutschland-krankenversichertennummer`](https://github.com/publicprojects-io/deutschland-krankenversichertennummer/tree/main/implementations/rust): same rules, same results.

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

Gradle (Kotlin DSL):

```kotlin
implementation("io.publicprojects:deutschland-krankenversichertennummer-with-kotlin:0.1.0")
```

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>deutschland-krankenversichertennummer-with-kotlin</artifactId>
  <version>0.1.0</version>
</dependency>
```

The package targets the JVM, Java 17 or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `io.publicprojects.deutschland_krankenversichertennummer`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.

## Quick start

```kotlin
import io.publicprojects.deutschland_krankenversichertennummer.DeutschlandKrankenversichertennummer

// A well-formed value passes.
DeutschlandKrankenversichertennummer.validate("A123456780") // null
DeutschlandKrankenversichertennummer.isValid("A123456780") // true

// A malformed value fails with the rule it broke.
DeutschlandKrankenversichertennummer.validate("\u00a7123456780") // ErrorKind.CHARACTERS
```

## Tutorial

### 1. Validate what the user typed

```kotlin
import io.publicprojects.deutschland_krankenversichertennummer.DeutschlandKrankenversichertennummer
import io.publicprojects.deutschland_krankenversichertennummer.ErrorKind
import io.publicprojects.deutschland_krankenversichertennummer.IdentifierException
import kotlin.test.*

val typed = "A123456780"
if (DeutschlandKrankenversichertennummer.validate(typed) == null) {
    // Accept the value.
}
assertTrue(DeutschlandKrankenversichertennummer.isValid(typed))
```

### 2. Tell the user what is wrong

```kotlin
import io.publicprojects.deutschland_krankenversichertennummer.DeutschlandKrankenversichertennummer
import io.publicprojects.deutschland_krankenversichertennummer.ErrorKind
import io.publicprojects.deutschland_krankenversichertennummer.IdentifierException
import kotlin.test.*

fun message(error: ErrorKind): String = when (error) {
    ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
    ErrorKind.LENGTH -> "This number has the wrong number of characters."
    ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
    ErrorKind.DATE -> "The date of birth in this number is not a real date."
    ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
}

val error = DeutschlandKrankenversichertennummer.validate("\u00a7123456780")
assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
```

### 3. Keep the validated value

```kotlin
import io.publicprojects.deutschland_krankenversichertennummer.DeutschlandKrankenversichertennummer
import io.publicprojects.deutschland_krankenversichertennummer.ErrorKind
import io.publicprojects.deutschland_krankenversichertennummer.IdentifierException
import kotlin.test.*

val id = DeutschlandKrankenversichertennummer.parse("A123456780")
assertEquals("A123456780", id.value)
assertEquals("stored 10 characters", "stored ${id.value.length} characters")
```

### 4. Normalize before storing

```kotlin
import io.publicprojects.deutschland_krankenversichertennummer.DeutschlandKrankenversichertennummer
import io.publicprojects.deutschland_krankenversichertennummer.ErrorKind
import io.publicprojects.deutschland_krankenversichertennummer.IdentifierException
import kotlin.test.*

assertEquals("A123456780", DeutschlandKrankenversichertennummer.compact("A123456780"))
```

### 5. Check many values at once

```kotlin
import io.publicprojects.deutschland_krankenversichertennummer.DeutschlandKrankenversichertennummer
import io.publicprojects.deutschland_krankenversichertennummer.ErrorKind
import io.publicprojects.deutschland_krankenversichertennummer.IdentifierException
import kotlin.test.*

val inputs = listOf("A123456780", "\u00a7123456780", "")
val accepted = inputs.filter { DeutschlandKrankenversichertennummer.isValid(it) }
assertEquals(listOf("A123456780"), accepted)

val problems = inputs.mapNotNull { DeutschlandKrankenversichertennummer.validate(it) }
assertEquals(2, problems.size)
```

### 6. Catch an invalid value

```kotlin
import io.publicprojects.deutschland_krankenversichertennummer.DeutschlandKrankenversichertennummer
import io.publicprojects.deutschland_krankenversichertennummer.ErrorKind
import io.publicprojects.deutschland_krankenversichertennummer.IdentifierException
import kotlin.test.*

val thrown = assertFailsWith<IdentifierException> { DeutschlandKrankenversichertennummer.parse("\u00a7123456780") }
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull(DeutschlandKrankenversichertennummer.parseOrNull("\u00a7123456780"))
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `A123456780` | `null` |
| `A123456781` | `ErrorKind.CHECKSUM` |
| `A12345678` | `ErrorKind.LENGTH` |
| `0123456780` | `ErrorKind.STRUCTURE` |
| `§123456780` | `ErrorKind.CHARACTERS` |

## Format

a random capital letter followed by eight random digits and a Luhn check digit.

## Validation rules

An upper-case letter, eight digits and a check digit. The letter is read as its two-digit place in the alphabet (A is 01), the ten digits are multiplied by 1 2 1 2 ..., each product's digits are added, and the sum modulo 10 is the check digit.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§123456780` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `A12345678` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0123456780` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `A123456781` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `DeutschlandKrankenversichertennummer.validate(value: String): ErrorKind?` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `DeutschlandKrankenversichertennummer.isValid(value: String): Boolean` | Check a value when only yes or no matters. |
| `DeutschlandKrankenversichertennummer.compact(value: String): String` | The normalized form that is validated and stored. |
| `DeutschlandKrankenversichertennummer` | A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
| `ErrorKind` | `CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE`, `STRUCTURE`; `description` gives a fixed description. |
| `IdentifierException` | Thrown by `parse`; `kind` names the rule. Extends `IllegalArgumentException`. |

Parameters are non-null `String`s; a Java caller passing null gets a `NullPointerException`, a programming error rather than invalid data. Full documentation is in the KDoc.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the KDoc and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiled with all warnings as errors; `DeutschlandKrankenversichertennummer` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).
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
mvn verify        # compile with all warnings (and -Wextra checks) as errors, then run the tests
```

## References

- [Krankenversichertennummer](https://de.wikipedia.org/wiki/Krankenversichertennummer)
- [Specification](spec/index.md)
- Lily Design System `deutschland-krankenversichertennummer-input` and `deutschland-krankenversichertennummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
