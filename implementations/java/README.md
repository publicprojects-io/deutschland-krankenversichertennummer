# deutschland-krankenversichertennummer-with-java

Validate the **Health Insurance Number (KVNR)** of **Germany** — Krankenversichertennummer (KVNR) (Deutschland) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`deutschland-krankenversichertennummer`](https://github.com/publicprojects-io/deutschland-krankenversichertennummer/tree/main/implementations/rust): same rules, same results.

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

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>deutschland-krankenversichertennummer-with-java</artifactId>
  <version>0.1.1</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:deutschland-krankenversichertennummer-with-java:0.1.1")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.deutschland_krankenversichertennummer` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.deutschland_krankenversichertennummer.DeutschlandKrankenversichertennummer;

// A well-formed value passes.
DeutschlandKrankenversichertennummer.validate("A123456780"); // Optional.empty
DeutschlandKrankenversichertennummer.isValid("A123456780"); // true

// A malformed value fails with the rule it broke.
DeutschlandKrankenversichertennummer.validate("\u00a7123456780"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.deutschland_krankenversichertennummer.DeutschlandKrankenversichertennummer;
import io.publicprojects.deutschland_krankenversichertennummer.ErrorKind;
import io.publicprojects.deutschland_krankenversichertennummer.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "A123456780";
if (DeutschlandKrankenversichertennummer.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(DeutschlandKrankenversichertennummer.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.deutschland_krankenversichertennummer.DeutschlandKrankenversichertennummer;
import io.publicprojects.deutschland_krankenversichertennummer.ErrorKind;
import io.publicprojects.deutschland_krankenversichertennummer.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

java.util.function.Function<ErrorKind, String> message = error -> switch (error) {
        case CHARACTERS -> "This number contains characters that are not allowed.";
        case LENGTH -> "This number has the wrong number of characters.";
        case CHECKSUM -> "This number looks mistyped: its check digit does not match.";
        case DATE -> "The date of birth in this number is not a real date.";
        case STRUCTURE -> "This number does not follow the issuing rules.";
};

Optional<ErrorKind> error = DeutschlandKrankenversichertennummer.validate("\u00a7123456780");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.deutschland_krankenversichertennummer.DeutschlandKrankenversichertennummer;
import io.publicprojects.deutschland_krankenversichertennummer.ErrorKind;
import io.publicprojects.deutschland_krankenversichertennummer.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

DeutschlandKrankenversichertennummer id = DeutschlandKrankenversichertennummer.parse("A123456780");
assertEquals("A123456780", id.value());
assertEquals("stored 10 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.deutschland_krankenversichertennummer.DeutschlandKrankenversichertennummer;
import io.publicprojects.deutschland_krankenversichertennummer.ErrorKind;
import io.publicprojects.deutschland_krankenversichertennummer.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("A123456780", DeutschlandKrankenversichertennummer.compact("A123456780"));
```

### 5. Check many values at once

```java
import io.publicprojects.deutschland_krankenversichertennummer.DeutschlandKrankenversichertennummer;
import io.publicprojects.deutschland_krankenversichertennummer.ErrorKind;
import io.publicprojects.deutschland_krankenversichertennummer.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("A123456780", "\u00a7123456780", "");
List<String> accepted = inputs.stream().filter(DeutschlandKrankenversichertennummer::isValid).toList();
assertEquals(List.of("A123456780"), accepted);

long problems = inputs.stream().map(DeutschlandKrankenversichertennummer::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.deutschland_krankenversichertennummer.DeutschlandKrankenversichertennummer;
import io.publicprojects.deutschland_krankenversichertennummer.ErrorKind;
import io.publicprojects.deutschland_krankenversichertennummer.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> DeutschlandKrankenversichertennummer.parse("\u00a7123456780"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(DeutschlandKrankenversichertennummer.tryParse("\u00a7123456780").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `A123456780` | `Optional.empty()` |
| `A123456781` | `Optional.of(ErrorKind.CHECKSUM)` |
| `A12345678` | `Optional.of(ErrorKind.LENGTH)` |
| `0123456780` | `Optional.of(ErrorKind.STRUCTURE)` |
| `§123456780` | `Optional.of(ErrorKind.CHARACTERS)` |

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
| `DeutschlandKrankenversichertennummer.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `DeutschlandKrankenversichertennummer.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `DeutschlandKrankenversichertennummer.compact(String) : String` | The normalized form that is validated and stored. |
| `DeutschlandKrankenversichertennummer` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
| `ErrorKind` | `CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE`, `STRUCTURE`; `description()` gives a fixed description. |
| `IdentifierException` | Thrown by `parse`; `kind()` names the rule. Extends `IllegalArgumentException`. |

A null string is a programming error, not invalid data: every method throws `NullPointerException` for it. Full documentation is in the Javadoc.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the Javadoc and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiled with `-Xlint:all -Werror`; the class is final and immutable.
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
mvn verify        # compile with all lint warnings as errors, then run the tests
mvn javadoc:javadoc
```

## References

- [Krankenversichertennummer](https://de.wikipedia.org/wiki/Krankenversichertennummer)
- [Specification](spec/index.md)
- Lily Design System `deutschland-krankenversichertennummer-input` and `deutschland-krankenversichertennummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
