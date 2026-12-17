# deutschland-krankenversichertennummer-with-c

Validate the **Health Insurance Number (KVNR)** of **Germany** — Krankenversichertennummer (KVNR) (Deutschland) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`deutschland-krankenversichertennummer`](https://github.com/publicprojects-io/deutschland-krankenversichertennummer/tree/main/implementations/rust): same rules, same results.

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

Copy `include/deutschland_krankenversichertennummer.h` and `src/deutschland_krankenversichertennummer.c` into your project, or build the static library:

```sh
make            # build/libdeutschland_krankenversichertennummer.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "deutschland_krankenversichertennummer.h"`.

## Quick start

```c
#include "deutschland_krankenversichertennummer.h"

/* A well-formed value passes. */
deutschland_krankenversichertennummer_validate("A123456780"); /* DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_OK */
deutschland_krankenversichertennummer_is_valid("A123456780"); /* true */

/* A malformed value fails with the rule it broke. */
deutschland_krankenversichertennummer_validate("§123456780"); /* DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "deutschland_krankenversichertennummer.h"

void example_validate(void) {
    const char *typed = "A123456780";
    if (deutschland_krankenversichertennummer_validate(typed) == DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_OK) {
        /* Accept the value. */
    }
    assert(deutschland_krankenversichertennummer_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "deutschland_krankenversichertennummer.h"

static const char *message(deutschland_krankenversichertennummer_result result) {
    switch (result) {
    case DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_OK:
        return "";
    case DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_LENGTH:
        return "This number has the wrong number of characters.";
    case DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_DATE:
        return "The date of birth in this number is not a real date.";
    case DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(deutschland_krankenversichertennummer_validate("§123456780")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "deutschland_krankenversichertennummer.h"

void example_parse(void) {
    deutschland_krankenversichertennummer_value id;
    if (deutschland_krankenversichertennummer_parse("A123456780", &id) == DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "A123456780") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "deutschland_krankenversichertennummer.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = deutschland_krankenversichertennummer_compact("A123456780", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "A123456780") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "deutschland_krankenversichertennummer.h"

void example_many(void) {
    const char *inputs[] = {"A123456780", "§123456780", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (deutschland_krankenversichertennummer_is_valid(inputs[i])) {
            accepted++;
        } else {
            problems++;
        }
    }
    assert(accepted == 1 && problems == 2);
}
```

### 6. Describe an invalid value

```c
#include <assert.h>
#include <string.h>
#include "deutschland_krankenversichertennummer.h"

void example_describe(void) {
    deutschland_krankenversichertennummer_result result = deutschland_krankenversichertennummer_validate("§123456780");
    assert(result == DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(deutschland_krankenversichertennummer_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `A123456780` | `DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_OK` |
| `A123456781` | `DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_CHECKSUM` |
| `A12345678` | `DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_LENGTH` |
| `0123456780` | `DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_STRUCTURE` |
| `§123456780` | `DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_CHARACTERS` |

## Format

a random capital letter followed by eight random digits and a Luhn check digit.

## Validation rules

An upper-case letter, eight digits and a check digit. The letter is read as its two-digit place in the alphabet (A is 01), the ten digits are multiplied by 1 2 1 2 ..., each product's digits are added, and the sum modulo 10 is the check digit.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§123456780` |
| `DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_LENGTH` | too few or too many characters once separators are removed | `A12345678` |
| `DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0123456780` |
| `DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `A123456781` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `deutschland_krankenversichertennummer_result deutschland_krankenversichertennummer_validate(const char *value)` | Check a value: `DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_OK`, or the kind of the first rule it broke. |
| `bool deutschland_krankenversichertennummer_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t deutschland_krankenversichertennummer_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `deutschland_krankenversichertennummer_validate_n`, `deutschland_krankenversichertennummer_is_valid_n`, `deutschland_krankenversichertennummer_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `deutschland_krankenversichertennummer_result deutschland_krankenversichertennummer_parse(const char *value, deutschland_krankenversichertennummer_value *out)` | Validate and keep the compact form in a `deutschland_krankenversichertennummer_value`. |
| `const char *deutschland_krankenversichertennummer_describe(deutschland_krankenversichertennummer_result result)` | A short description of the rule, which never contains any part of the input. |
| `deutschland_krankenversichertennummer_result` | `DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_OK` (0), `DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_CHARACTERS`, `DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_LENGTH`, `DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_CHECKSUM`, `DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_DATE`, `DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `deutschland_krankenversichertennummer_` or `DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/deutschland_krankenversichertennummer.h`.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the Doxygen comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Built with `-std=c11 -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion`, and tested under AddressSanitizer and UndefinedBehaviorSanitizer; byte-level ASCII tests, as the Rust crate's.
- **No allocation in the common case.** The compact form is built in a 256-byte stack buffer; only a compact form longer than that (far beyond any identifier) is built on the heap, so even a very long string gets exactly the Rust crate's answer.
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
make test    # unit tests, worked examples, README examples, sanitizer run
make clean
```

## References

- [Krankenversichertennummer](https://de.wikipedia.org/wiki/Krankenversichertennummer)
- [Specification](spec/index.md)
- Lily Design System `deutschland-krankenversichertennummer-input` and `deutschland-krankenversichertennummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
