//! # Health Insurance Number (KVNR) — Germany
//!
//! Validate the Health Insurance Number (KVNR) of Germany (Krankenversichertennummer (KVNR)).
//!
//! Lifelong federal health-insurance identifier: one random uppercase letter followed by eight
//! random digits and a Luhn check digit, carried on the electronic health card (elektronische
//! Gesundheitskarte, eGK).
//!
//! **Where to find it:** German electronic health insurance card (eGK), insurer correspondence, and
//! prescriptions.
//!
//! |  |  |
//! |---|---|
//! | Country | Germany (Deutschland), ISO 3166 code `DE` |
//! | Identifier | Health Insurance Number (KVNR) |
//! | Native name | Krankenversichertennummer (KVNR) |
//! | Check digit | yes, verified by this crate |
//! | Errors this crate can report | [`Error::Characters`], [`Error::Length`], [`Error::Structure`], [`Error::Checksum`] |
//!
//! ## Format
//!
//! a random capital letter followed by eight random digits and a Luhn check digit.
//!
//! ## Validation rules
//!
//! An upper-case letter, eight digits and a check digit. The letter is read as its two-digit place
//! in the alphabet (A is 01), the ten digits are multiplied by 1 2 1 2 ..., each product's digits
//! are added, and the sum modulo 10 is the check digit.
//!
//! The rules are tried in order and the first one broken is reported:
//!
//! - [`Error::Characters`]: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
//! - [`Error::Length`]: too few or too many characters once separators are removed.
//! - [`Error::Structure`]: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
//! - [`Error::Checksum`]: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
//!
//! A string that breaks a rule is invalid data, so it is reported, never repaired: nothing is
//! trimmed to length, padded, re-cased or guessed. A value that passes is well formed; it does not
//! prove that the identifier was issued, or that it belongs to the person presenting it.
//!
//! ## Normalization
//!
//! The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
//! See [`compact`].
//!
//! ## Quick start
//!
//! ```
//! use deutschland_krankenversichertennummer::{is_valid, validate, Error};
//!
//! assert_eq!(validate("A123456780"), Ok(()));
//! assert!(is_valid("A123456780"));
//! assert_eq!(validate("§123456780"), Err(Error::Characters));
//! ```
//!
//! ## Handling errors
//!
//! Every [`Error`] variant names the rule that failed, so a form can say exactly what is wrong.
//!
//! ```
//! use deutschland_krankenversichertennummer::{validate, Error};
//!
//! match validate("A123456780") {
//!     Ok(()) => println!("valid"),
//!     Err(Error::Characters) => println!("characters: {error_text}", error_text = Error::Characters),
//!     Err(Error::Length) => println!("length: {error_text}", error_text = Error::Length),
//!     Err(Error::Structure) => println!("structure: {error_text}", error_text = Error::Structure),
//!     Err(Error::Checksum) => println!("checksum: {error_text}", error_text = Error::Checksum),
//!     Err(other) => println!("invalid: {other}"),
//! }
//! ```
//!
//! ## Keeping a validated value
//!
//! [`DeutschlandKrankenversichertennummer`] holds an identifier that has passed [`validate`], in
//! its [`compact`] form, so code that
//! receives one never needs to validate it again.
//!
//! ```
//! use deutschland_krankenversichertennummer::DeutschlandKrankenversichertennummer;
//!
//! let id: DeutschlandKrankenversichertennummer = "A123456780".parse()?;
//! assert_eq!(id.as_str(), "A123456780");
//! # Ok::<(), deutschland_krankenversichertennummer::Error>(())
//! ```
//!
//! ## Worked examples
//!
//! ```
//! use deutschland_krankenversichertennummer::{validate, Error};
//!
//! assert_eq!(validate("A123456780"), Ok(()));
//! assert_eq!(validate("A123456781"), Err(Error::Checksum));
//! assert_eq!(validate("A12345678"), Err(Error::Length));
//! assert_eq!(validate("0123456780"), Err(Error::Structure));
//! assert_eq!(validate("§123456780"), Err(Error::Characters));
//! ```
//!
//! ## Privacy
//!
//! A national identifier is personal data. Validate it where it is entered, store it only where
//! it is needed, and keep it out of logs, URLs and error messages. This crate never logs, stores or
//! transmits anything; [`Error`] values carry no part of the input.
//!
//! ## Specification
//!
//! The contract this crate implements, with every rule and worked example, is in `spec/index.md`
//! in the crate's source. The spec is the source of truth: a change to a rule changes the spec,
//! the code, this documentation and the tests together.
//!
//! ## References
//!
//! - [Krankenversichertennummer](https://de.wikipedia.org/wiki/Krankenversichertennummer)
//! - Lily Design System `deutschland-krankenversichertennummer-input` and `deutschland-krankenversichertennummer-view` components, whose documented format
//!   and validator this crate follows.
//!
#![forbid(unsafe_code)]
#![deny(missing_docs)]
#![deny(clippy::pedantic)]

use core::fmt;
use core::str::FromStr;

/// Why an identifier failed validation: which rule it broke.
///
/// [`validate`] reports the first rule broken. The variants are the same in every identifier
/// crate of this family, so code that handles several identifiers can treat their errors alike.
/// An `Error` carries no part of the rejected input, so it is safe to log.
///
/// # Examples
///
/// ```
/// use deutschland_krankenversichertennummer::{validate, Error};
///
/// let error = validate("§123456780").unwrap_err();
/// assert_eq!(error, Error::Characters);
/// assert_eq!(error.to_string(), "characters that cannot appear in this identifier");
/// ```
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub enum Error {
    /// Characters that cannot appear in this identifier. This crate reports it for a character
    /// outside the identifier's alphabet, such as a letter where only digits belong, a lower-case
    /// letter, or a symbol.
    ///
    /// ```
    /// assert_eq!(deutschland_krankenversichertennummer::validate("§123456780"), Err(deutschland_krankenversichertennummer::Error::Characters));
    /// ```
    Characters,

    /// The wrong number of characters. This crate reports it for too few or too many characters
    /// once separators are removed.
    ///
    /// ```
    /// assert_eq!(deutschland_krankenversichertennummer::validate("A12345678"), Err(deutschland_krankenversichertennummer::Error::Length));
    /// ```
    Length,

    /// The check digit or check letter does not match. This crate reports it for the check digit or
    /// check letter does not match the rest of the number, which usually means a typing mistake.
    ///
    /// ```
    /// assert_eq!(deutschland_krankenversichertennummer::validate("A123456781"), Err(deutschland_krankenversichertennummer::Error::Checksum));
    /// ```
    Checksum,

    /// An embedded date of birth that is not a real calendar date. This identifier's rules never
    /// report this variant; it exists so that every identifier crate has the same error type.
    Date,

    /// Another structural rule of the scheme (an unassigned prefix, a reserved block, an impossible
    /// serial). This crate reports it for a rule of the scheme is broken, such as an unassigned
    /// prefix, a reserved block, a region code that does not exist, or a serial that is never
    /// issued.
    ///
    /// ```
    /// assert_eq!(deutschland_krankenversichertennummer::validate("0123456780"), Err(deutschland_krankenversichertennummer::Error::Structure));
    /// ```
    Structure,
}

/// Writes a short lower-case description of the rule that failed, suitable for a log line or
/// as the basis of a user-facing message.
impl fmt::Display for Error {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(match self {
            Self::Characters => "characters that cannot appear in this identifier",
            Self::Length => "the wrong number of characters",
            Self::Checksum => "the check digit or check letter does not match",
            Self::Date => "an embedded date that is not a real calendar date",
            Self::Structure => "a structural rule of the scheme is broken",
        })
    }
}

/// `Error` is a standard error, so it works with `?`, `Box<dyn std::error::Error>` and error
/// reporting crates.
impl std::error::Error for Error {}

/// Short alias used by the validator below, so that each rule reads `Err(E::Checksum)`.
type E = Error;

/// Validates a Health Insurance Number (KVNR) (Germany).
///
/// An upper-case letter, eight digits and a check digit. The letter is read as its two-digit place
/// in the alphabet (A is 01), the ten digits are multiplied by 1 2 1 2 ..., each product's digits
/// are added, and the sum modulo 10 is the check digit.
///
/// The value is first reduced to its [`compact`] form; the rules then run in order and the
/// first one broken is returned.
///
/// # Arguments
///
/// * `value` — the identifier as typed or stored, with or without separators.
///
/// # Returns
///
/// `Ok(())` when every rule passes. A passing value is well formed; it is not proof that the
/// identifier was issued.
///
/// # Errors
///
/// - [`Error::Characters`]: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
/// - [`Error::Length`]: too few or too many characters once separators are removed.
/// - [`Error::Structure`]: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
/// - [`Error::Checksum`]: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
///
/// # Examples
///
/// ```
/// use deutschland_krankenversichertennummer::{validate, Error};
///
/// assert_eq!(validate("A123456780"), Ok(()));
/// assert_eq!(validate("§123456780"), Err(Error::Characters));
/// ```
pub fn validate(value: &str) -> Result<(), Error> {
    // Separators are removed first, then the identifier's own rules run on what remains.
    validate_compact(&compact(value))
}

/// True when [`validate`] accepts the identifier.
///
/// Use it where only a yes or no is needed, such as filtering a list; use [`validate`] when the
/// reason for a rejection matters.
///
/// # Examples
///
/// ```
/// use deutschland_krankenversichertennummer::is_valid;
///
/// assert!(is_valid("A123456780"));
/// assert!(!is_valid(""));
/// ```
#[must_use]
pub fn is_valid(value: &str) -> bool {
    validate(value).is_ok()
}

/// A Health Insurance Number (KVNR) (Germany) that has passed [`validate`], held in its
/// [`compact`] form.
///
/// The only ways to make one are [`DeutschlandKrankenversichertennummer::parse`], [`str::parse`] and [`TryFrom<&str>`], and each
/// validates first, so holding a `DeutschlandKrankenversichertennummer` proves the value is well formed. Equality, ordering
/// and hashing use the compact form, so two spellings of the same identifier compare equal.
///
/// # Examples
///
/// ```
/// use deutschland_krankenversichertennummer::DeutschlandKrankenversichertennummer;
///
/// let id: DeutschlandKrankenversichertennummer = "A123456780".parse()?;
/// assert_eq!(id.as_str(), "A123456780");
/// assert_eq!(id.to_string(), "A123456780");
/// # Ok::<(), deutschland_krankenversichertennummer::Error>(())
/// ```
#[derive(Debug, Clone, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct DeutschlandKrankenversichertennummer(String);

impl DeutschlandKrankenversichertennummer {
    /// Validates the identifier and keeps its [`compact`] form.
    ///
    /// # Errors
    ///
    /// The first rule the identifier breaks, as an [`Error`]; see [`validate`].
    ///
    /// # Examples
    ///
    /// ```
    /// use deutschland_krankenversichertennummer::{DeutschlandKrankenversichertennummer, Error};
    ///
    /// assert!(DeutschlandKrankenversichertennummer::parse("A123456780").is_ok());
    /// assert_eq!(DeutschlandKrankenversichertennummer::parse("§123456780"), Err(Error::Characters));
    /// ```
    pub fn parse(value: &str) -> Result<Self, Error> {
        let normalized = compact(value);
        validate_compact(&normalized)?;
        Ok(Self(normalized))
    }

    /// The identifier in its [`compact`] form.
    ///
    /// # Examples
    ///
    /// ```
    /// let id = deutschland_krankenversichertennummer::DeutschlandKrankenversichertennummer::parse("A123456780").unwrap();
    /// assert_eq!(id.as_str(), "A123456780");
    /// ```
    #[must_use]
    pub fn as_str(&self) -> &str {
        &self.0
    }

    /// The identifier in its [`compact`] form, as an owned string.
    ///
    /// # Examples
    ///
    /// ```
    /// let id = deutschland_krankenversichertennummer::DeutschlandKrankenversichertennummer::parse("A123456780").unwrap();
    /// assert_eq!(id.into_string(), "A123456780");
    /// ```
    #[must_use]
    pub fn into_string(self) -> String {
        self.0
    }
}

/// Parses with [`DeutschlandKrankenversichertennummer::parse`], so `"...".parse::<DeutschlandKrankenversichertennummer>()` validates.
impl FromStr for DeutschlandKrankenversichertennummer {
    type Err = Error;

    fn from_str(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Converts with [`DeutschlandKrankenversichertennummer::parse`], so `DeutschlandKrankenversichertennummer::try_from("...")` validates.
impl TryFrom<&str> for DeutschlandKrankenversichertennummer {
    type Error = Error;

    fn try_from(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Writes the [`compact`] form, without separators.
impl fmt::Display for DeutschlandKrankenversichertennummer {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}

/// Borrows the [`compact`] form.
impl AsRef<str> for DeutschlandKrankenversichertennummer {
    fn as_ref(&self) -> &str {
        &self.0
    }
}

/// The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
///
/// [`validate`] calls this first, and [`DeutschlandKrankenversichertennummer`] stores its result. It never fails and never
/// panics: validation, not normalization, decides whether the value is acceptable. Applying it
/// twice gives the same result as applying it once.
///
/// # Examples
///
/// ```
/// assert_eq!(deutschland_krankenversichertennummer::compact("A123456780"), "A123456780");
/// ```
#[must_use]
pub fn compact(value: &str) -> String {
    strip_separators(value)
}

// ---------------------------------------------------------------------------------------------
// The validator. It receives the compact form and applies the scheme's rules in order,
// returning the first rule broken. Every slice it takes is preceded by a character or
// length check, so slicing never splits a multi-byte character and never panics.

fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits and upper-case letters may appear (else Characters).
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // Always ten characters (else Length).
    if s.len() != 10 {
        return Err(E::Length);
    }
    let b = s.as_bytes();
    // Layout: position 1 a letter, positions 2-9 the serial, position 10 the check digit.
    // A letter elsewhere or a digit in front is Structure.
    if !b[0].is_ascii_uppercase() || !is_digits(&s[1..]) {
        return Err(E::Structure);
    }
    // The letter's place in the alphabet, 1 (A) to 26 (Z).
    let position = u32::from(b[0] - b'A' + 1);
    // Write that place as two digits (A becomes 0 1, Z becomes 2 6) ...
    let mut digits = vec![position / 10, position % 10];
    // ... followed by the eight serial digits, giving the ten digits that are checked.
    digits.extend(digits_of(&s[1..9]));
    // Multiply the ten digits by 1, 2, 1, 2, ... and add the digits of each product (so a
    // doubled 7 = 14 contributes 1 + 4 = 5), as in the Luhn scheme.
    let sum: u32 = digits
        .iter()
        .enumerate()
        .map(|(i, n)| {
            let product = n * if i % 2 == 0 { 1 } else { 2 };
            product / 10 + product % 10
        })
        .sum();
    // The last digit of the sum is the check digit in position 10 (else Checksum).
    if sum % 10 == u32::from(b[9] - b'0') {
        Ok(())
    } else {
        Err(E::Checksum)
    }
}

// ---------------------------------------------------------------------------------------------
// Private helpers. Each identifier crate carries its own copy of the helpers it uses, so the
// crates share no code and have no dependencies.

/// The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
fn strip_separators(value: &str) -> String {
    value
        .chars()
        .filter(|c| !matches!(c, ' ' | '.' | '-' | '/'))
        .collect()
}

/// True when `s` is non-empty and every character is an ASCII digit.
fn is_digits(s: &str) -> bool {
    !s.is_empty() && s.bytes().all(|b| b.is_ascii_digit())
}

/// True when `s` is non-empty and every character is an ASCII digit or upper-case letter.
fn is_upper_alnum(s: &str) -> bool {
    !s.is_empty()
        && s.bytes()
            .all(|b| b.is_ascii_digit() || b.is_ascii_uppercase())
}

/// The value of each character of an all-digit string.
fn digits_of(s: &str) -> Vec<u32> {
    s.bytes().map(|b| u32::from(b.wrapping_sub(b'0'))).collect()
}

/// The README's code examples, compiled and run as doctests so that the README cannot drift
/// from the code.
#[cfg(doctest)]
#[doc = include_str!("../README.md")]
pub struct ReadmeDoctests;

#[cfg(test)]
mod tests {
    use super::*;

    /// The documented example is valid, and every constructor agrees with `validate`.
    #[test]
    fn example_is_valid() {
        assert_eq!(validate("A123456780"), Ok(()));
        assert!(is_valid("A123456780"));
        let id = DeutschlandKrankenversichertennummer::parse("A123456780").unwrap();
        assert_eq!(id.as_str(), compact("A123456780"));
        assert_eq!(id.as_str(), "A123456780");
        assert_eq!(id.to_string(), id.as_ref());
        assert_eq!(
            DeutschlandKrankenversichertennummer::try_from("A123456780"),
            Ok(id.clone())
        );
        assert_eq!(
            "A123456780".parse::<DeutschlandKrankenversichertennummer>(),
            Ok(id.clone())
        );
        assert_eq!(id.into_string(), compact("A123456780"));
    }

    /// Every worked example in the spec gives the documented result.
    #[test]
    fn worked_examples() {
        assert_eq!(validate("A123456780"), Ok(()));
        assert_eq!(validate("A123456781"), Err(E::Checksum));
        assert_eq!(validate("A12345678"), Err(E::Length));
        assert_eq!(validate("0123456780"), Err(E::Structure));
        assert_eq!(validate("§123456780"), Err(E::Characters));
    }

    /// Invariant: `compact` is idempotent, and validating a value or its compact form agrees.
    #[test]
    fn compact_is_idempotent() {
        for (value, _) in WORKED {
            let once = compact(value);
            assert_eq!(compact(&once), once);
            assert_eq!(validate(value), validate(&once));
        }
    }

    /// Invariant: validation is total. No input panics, including multi-byte characters at
    /// every position and strings of every length up to well past the identifier's.
    #[test]
    fn never_panics() {
        let example: Vec<char> = "A123456780".chars().collect();
        for i in 0..example.len() {
            for replacement in ['é', '€', '𝟘', '\u{0}', 'a', 'Z', '-', ' '] {
                let mut chars = example.clone();
                chars[i] = replacement;
                let value: String = chars.iter().collect();
                let _ = validate(&value);
                let _ = compact(&value);
            }
        }
        // A two-byte character in place of two one-byte characters keeps the byte length the
        // same, which catches a validator that checks the length in bytes and then slices.
        for i in 0..example.len().saturating_sub(1) {
            for replacement in ['é', 'ß', 'Ñ'] {
                let mut chars = example.clone();
                chars[i] = replacement;
                chars.remove(i + 1);
                let _ = validate(&chars.iter().collect::<String>());
            }
        }
        for n in 0..40 {
            for c in ['0', '9', 'A', 'é', '€', '§'] {
                let _ = validate(&c.to_string().repeat(n));
            }
        }
    }

    /// Invariant: an `Error` displays as a fixed description and never echoes the input.
    #[test]
    fn errors_do_not_echo_input() {
        let error = validate("§123456780").unwrap_err();
        assert_eq!(error, E::Characters);
        assert!(!error.to_string().contains('§'));
        assert_eq!(
            E::Checksum.to_string(),
            "the check digit or check letter does not match"
        );
    }

    /// The worked examples, shared by the tests above.
    const WORKED: &[(&str, Result<(), Error>)] = &[
        ("A123456780", Ok(())),
        ("A123456781", Err(Error::Checksum)),
        ("A12345678", Err(Error::Length)),
        ("0123456780", Err(Error::Structure)),
        ("§123456780", Err(Error::Characters)),
    ];

    /// The `WORKED` table and the assertions in `worked_examples` agree.
    #[test]
    fn worked_table() {
        for (value, expected) in WORKED {
            assert_eq!(validate(value), *expected, "{value}");
        }
    }

    #[test]
    fn covers_worked_cases() {
        assert_eq!(validate("0123456780"), Err(E::Structure));
    }
}
