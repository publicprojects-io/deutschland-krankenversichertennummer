---
title: "Algorithm: Health Insurance Number (KVNR) (Germany)"
identifier: deutschland-krankenversichertennummer
version: 0.1.0
status: accepted
---

# Algorithm: Health Insurance Number (KVNR) (Germany)

This document defines `validate` and `compact` exactly. It is written from the reference
implementation, the Rust crate [`deutschland-krankenversichertennummer`](https://github.com/publicprojects-io/deutschland-krankenversichertennummer/tree/main/implementations/rust) (validator `deutschland-krankenversichertennummer`), and
its comments; an implementation that follows it gives the same result as the Rust crate for every
input ([REQ-11](requirements.md#req-11)).

## Conventions

- Strings are sequences of characters (Unicode scalar values). `len(s)` is the number of
  **bytes** of the UTF-8 encoding of `s`; once a step has established that `s` is all ASCII,
  bytes and characters coincide. Where a length is measured before the ASCII check, the steps
  say so.
- Positions are 0-based. `s[i]` is the character at position `i`; `s[a..b]` is the characters
  at positions `a` to `b - 1`; `s[a..]` runs to the end.
- `report K` stops and returns the error kind `K`; `accept` stops and returns success. `x mod n`
  is the non-negative remainder. Integer arithmetic is exact unless a step says otherwise.
- `code(c)` is the code point of a character; `utf8(s)` is the sequence of bytes of the UTF-8
  encoding of `s`. Character tests are ASCII-only: a digit is `0`-`9`,
  an upper-case letter is `A`-`Z`, and no other Unicode digit or letter qualifies.
- Helpers called by name are defined in [Helpers](#helpers) at the end.

## Overview

```text
function validate(value):
    return validate_compact(compact(value))

function is_valid(value):
    return validate(value) is success
```

Normalization: `compact(value) = strip_separators(value)`: every space, full stop `.`, hyphen-minus `-` and solidus `/` is removed; nothing else is touched. See [strip_separators](#strip_separators).

Summary of the rules: An upper-case letter, eight digits and a check digit. The letter is read as its two-digit place in the alphabet (A is 01), the ten digits are multiplied by 1 2 1 2 ..., each product's digits are added, and the sum modulo 10 is the check digit.

The error kinds this identifier can report, in the order its rules first reach them:

1. `Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `Length`: too few or too many characters once separators are removed.
3. `Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters.** `is_upper_alnum(s)` must hold (non-empty, only ASCII digits and upper-case
   letters), else report `Characters`.
2. **Length.** `len(s)` must be 10, else report `Length` (`s` is ASCII after step 1).
3. **Structure.** `s[0]` must be an upper-case letter and `s[1..10]` all digits (`is_digits`),
   else report `Structure`.
4. **Check digit.** `position = s[0] - 'A' + 1` (1 to 26). The ten digits checked are
   `position div 10`, `position mod 10`, then `digits_of(s[1..9])`. Multiply them by 1, 2, 1,
   2, ... (weight 1 at even index, 2 at odd index) and add the digit sum of each product
   (`product div 10 + product mod 10`). `sum mod 10` must equal the digit `s[9]`, else report
   `Checksum`.
5. Accept.

## Pseudocode

```text
function validate_compact(s):
    if not is_upper_alnum(s):
        report Characters                                      # Characters
    if len(s) != 10:
        report Length                                          # Length
    if s[0] not in "A".."Z" or not is_digits(s[1..]):
        report Structure                                       # Structure
    position = s[0] - 'A' + 1
    digits = [position div 10, position mod 10] + digits_of(s[1..9])
    sum = 0
    for i in 0..10:
        product = digits[i] * (1 if i mod 2 == 0 else 2)
        sum = sum + product div 10 + product mod 10
    if sum mod 10 != s[9] - '0':
        report Checksum                                        # Checksum
    accept
```

## Notes

- The letter is read as two digits: `A` is 0 1, `J` is 1 0, `Z` is 2 6.
- Lower-case letters and non-ASCII characters fail step 1 and are `Characters`.

## Helpers

The shared helpers this algorithm uses, with the same names and meaning as in the reference
implementation.

### strip_separators

`strip_separators(value) -> string`

The value with every space (U+0020), full stop `.`, hyphen-minus `-` and solidus `/` removed. Every
other character, including other whitespace and non-ASCII characters, is kept in order.

```text
function strip_separators(value):
    out = ""
    for each character c of value:
        if c is not one of ' ', '.', '-', '/':
            out = out + c
    return out
```

### is_digits

`is_digits(s) -> boolean`

True when `s` is non-empty and every character is an ASCII digit `0`-`9`.

```text
function is_digits(s):
    return len(s) > 0 and every character of s is in '0'..'9'
```

### is_upper_alnum

`is_upper_alnum(s) -> boolean`

True when `s` is non-empty and every character is an ASCII digit or an ASCII upper-case letter.

```text
function is_upper_alnum(s):
    return len(s) > 0 and every character of s is in '0'..'9' or 'A'..'Z'
```

### digits_of

`digits_of(s) -> list of integers`

The value 0-9 of each character of an all-digit string, in order. Precisely, for each UTF-8
byte `b` of `s` the value is `(b - 48) mod 256`: meaningful for the digits `0`-`9`, and for an
ASCII letter its distance from `0` (`A` gives 17).

```text
function digits_of(s):
    return [(b - 48) mod 256 for each byte b of utf8(s)]
```

## Source

The reference implementation is section `deutschland-krankenversichertennummer` of `generator/defs/deutschland-krankenversichertennummer/defs/rust.rs` in the Rust
generator, emitted as the crate [`deutschland-krankenversichertennummer`](https://github.com/publicprojects-io/deutschland-krankenversichertennummer/tree/main/implementations/rust).
