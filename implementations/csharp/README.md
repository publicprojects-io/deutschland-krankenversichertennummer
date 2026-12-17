# PublicProjects.DeutschlandKrankenversichertennummer

Validate the **Health Insurance Number (KVNR)** of **Germany** — Krankenversichertennummer (KVNR) (Deutschland) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`deutschland-krankenversichertennummer`](https://github.com/publicprojects-io/deutschland-krankenversichertennummer/tree/main/implementations/rust): same rules, same results.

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
dotnet add package PublicProjects.DeutschlandKrankenversichertennummer
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
DeutschlandKrankenversichertennummer.Validate("A123456780"); // null
DeutschlandKrankenversichertennummer.IsValid("A123456780"); // true

// A malformed value fails with the rule it broke.
DeutschlandKrankenversichertennummer.Validate("\u00a7123456780"); // DeutschlandKrankenversichertennummerError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "A123456780";
if (DeutschlandKrankenversichertennummer.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(DeutschlandKrankenversichertennummer.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(DeutschlandKrankenversichertennummerError error) => error switch
{
        DeutschlandKrankenversichertennummerError.Characters => "This number contains characters that are not allowed.",
        DeutschlandKrankenversichertennummerError.Length => "This number has the wrong number of characters.",
        DeutschlandKrankenversichertennummerError.Checksum => "This number looks mistyped: its check digit does not match.",
        DeutschlandKrankenversichertennummerError.Date => "The date of birth in this number is not a real date.",
        DeutschlandKrankenversichertennummerError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = DeutschlandKrankenversichertennummer.Validate("\u00a7123456780");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(DeutschlandKrankenversichertennummer id) => $"stored {id.Value.Length} characters";

var id = DeutschlandKrankenversichertennummer.Parse("A123456780");
Assert.Equal("A123456780", id.Value);
Assert.Equal("stored 10 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("A123456780", DeutschlandKrankenversichertennummer.Compact("A123456780"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["A123456780", "\u00a7123456780", ""];
var accepted = inputs.Where(DeutschlandKrankenversichertennummer.IsValid).ToArray();
Assert.Equal(new[] { "A123456780" }, accepted);

var problems = inputs.Select(DeutschlandKrankenversichertennummer.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<DeutschlandKrankenversichertennummerException>(() => DeutschlandKrankenversichertennummer.Parse("\u00a7123456780"));
Assert.Equal(DeutschlandKrankenversichertennummerError.Characters, thrown.Error);
Assert.False(DeutschlandKrankenversichertennummer.TryParse("\u00a7123456780", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `A123456780` | `null` |
| `A123456781` | `DeutschlandKrankenversichertennummerError.Checksum` |
| `A12345678` | `DeutschlandKrankenversichertennummerError.Length` |
| `0123456780` | `DeutschlandKrankenversichertennummerError.Structure` |
| `§123456780` | `DeutschlandKrankenversichertennummerError.Characters` |

## Format

a random capital letter followed by eight random digits and a Luhn check digit.

## Validation rules

An upper-case letter, eight digits and a check digit. The letter is read as its two-digit place in the alphabet (A is 01), the ten digits are multiplied by 1 2 1 2 ..., each product's digits are added, and the sum modulo 10 is the check digit.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `DeutschlandKrankenversichertennummerError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§123456780` |
| `DeutschlandKrankenversichertennummerError.Length` | too few or too many characters once separators are removed | `A12345678` |
| `DeutschlandKrankenversichertennummerError.Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0123456780` |
| `DeutschlandKrankenversichertennummerError.Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `A123456781` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `DeutschlandKrankenversichertennummer.Validate(string) : DeutschlandKrankenversichertennummerError?` | Check a value; on failure, name the rule it broke. |
| `DeutschlandKrankenversichertennummer.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `DeutschlandKrankenversichertennummer.Compact(string) : string` | The normalized form that is validated and stored. |
| `DeutschlandKrankenversichertennummer` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `DeutschlandKrankenversichertennummerError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `DeutschlandKrankenversichertennummer.Describe(DeutschlandKrankenversichertennummerError) : string` | A fixed description of each error kind. |
| `DeutschlandKrankenversichertennummerException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

A null string is a programming error, not invalid data: `Validate`, `Compact` and `Parse` throw `ArgumentNullException`, while `IsValid` and `TryParse` return false. Full documentation is in the XML documentation comments.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the XML documentation and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Nullable reference types, warnings as errors, and the recommended .NET analyzers; trimming- and AOT-compatible.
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
dotnet test     # unit tests, worked examples and the README examples
dotnet pack -c Release
```

## References

- [Krankenversichertennummer](https://de.wikipedia.org/wiki/Krankenversichertennummer)
- [Specification](spec/index.md)
- Lily Design System `deutschland-krankenversichertennummer-input` and `deutschland-krankenversichertennummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
