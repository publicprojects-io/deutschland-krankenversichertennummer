/**
 * @file deutschland_krankenversichertennummer.h
 * @brief Validate the Health Insurance Number (KVNR) of Germany (Krankenversichertennummer (KVNR)).
 *
 * Lifelong federal health-insurance identifier: one random uppercase letter followed by eight
 * random digits and a Luhn check digit, carried on the electronic health card (elektronische
 * Gesundheitskarte, eGK).
 *
 * An upper-case letter, eight digits and a check digit. The letter is read as its two-digit place
 * in the alphabet (A is 01), the ten digits are multiplied by 1 2 1 2 ..., each product's digits
 * are added, and the sum modulo 10 is the check digit.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_CHARACTERS: a character outside the identifier's
 *   alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_LENGTH: too few or too many characters once separators
 *   are removed.
 * - DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_STRUCTURE: a rule of the scheme is broken, such as an
 *   unassigned prefix, a reserved block, a region code that does not exist, or a serial that is
 *   never issued.
 * - DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_CHECKSUM: the check digit or check letter does not match
 *   the rest of the number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * Strings are NUL-terminated and read as bytes (UTF-8), exactly as the Rust crate reads its
 * &str. Every function is total: it returns for any string of any length and any bytes, never
 * reads or writes out of bounds, and keeps no state, so it is safe to call from any thread.
 *
 * This library is the C twin of the Rust crate deutschland-krankenversichertennummer: same rules,
 * same error kinds, same worked examples. The contract is in spec/index.md.
 */
#ifndef DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_H
#define DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_H

#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * The result of validation: DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_OK, or why the identifier failed
 * (which rule it broke).
 *
 * The error kinds are the same in every identifier library of this family, and match the Rust
 * crates' Error variants. Describe one with deutschland_krankenversichertennummer_describe(); the
 * description never contains any part of the input, so it is safe to log.
 */
typedef enum deutschland_krankenversichertennummer_result {
    /** Every rule passes: the value is well formed. */
    DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_OK = 0,
    /**
     * Characters: Characters that cannot appear in this identifier. For this identifier: a
     * character outside the identifier's alphabet, such as a letter where only digits belong, a
     * lower-case letter, or a symbol.
     */
    DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_CHARACTERS = 1,
    /**
     * Length: The wrong number of characters. For this identifier: too few or too many characters
     * once separators are removed.
     */
    DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_LENGTH = 2,
    /**
     * Checksum: The check digit or check letter does not match. For this identifier: the check
     * digit or check letter does not match the rest of the number, which usually means a typing
     * mistake.
     */
    DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_CHECKSUM = 3,
    /**
     * Date: An embedded date of birth that is not a real calendar date. Never reported by this
     * identifier; it exists so that every identifier package has the same error kinds.
     */
    DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_DATE = 4,
    /**
     * Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
     * impossible serial). For this identifier: a rule of the scheme is broken, such as an
     * unassigned prefix, a reserved block, a region code that does not exist, or a serial that is
     * never issued.
     */
    DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_STRUCTURE = 5,
} deutschland_krankenversichertennummer_result;

/**
 * The size of deutschland_krankenversichertennummer_value::compact: longer than the compact form of
 * any valid value.
 */
#define DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_VALUE_CAPACITY 64

/**
 * A Health Insurance Number (KVNR) (Germany) that has passed
 * deutschland_krankenversichertennummer_validate(), held in its compact form. Make one with
 * deutschland_krankenversichertennummer_parse(); two spellings of one identifier give equal compact
 * strings (compare them with strcmp).
 */
typedef struct deutschland_krankenversichertennummer_value {
    /** The compact form, NUL-terminated. */
    char compact[DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_VALUE_CAPACITY];
} deutschland_krankenversichertennummer_value;

/**
 * Validates a Health Insurance Number (KVNR) (Germany). The value is first reduced to its compact
 * form (see deutschland_krankenversichertennummer_compact()); the rules then run in order and the
 * first one broken is returned. A passing value is well formed; it is not proof that the identifier
 * was issued.
 *
 * @param value A NUL-terminated string, read as UTF-8 bytes. NULL is rejected as
 *              DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_CHARACTERS.
 * @return DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_OK when every rule passes, otherwise the kind of
 *     the first rule broken.
 */
deutschland_krankenversichertennummer_result deutschland_krankenversichertennummer_validate(const char *value);

/**
 * True when deutschland_krankenversichertennummer_validate() returns
 * DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_OK.
 *
 * @param value A NUL-terminated string, or NULL (which is not valid).
 */
bool deutschland_krankenversichertennummer_is_valid(const char *value);

/**
 * As deutschland_krankenversichertennummer_validate(), for a string given by its bytes and length
 * rather than NUL-terminated, so
 * it may contain NUL bytes (which no identifier allows).
 *
 * @param value  The bytes of the string; NULL is rejected as
 *               DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_CHARACTERS.
 * @param length The number of bytes.
 */
deutschland_krankenversichertennummer_result deutschland_krankenversichertennummer_validate_n(const char *value, size_t length);

/**
 * True when deutschland_krankenversichertennummer_validate_n() returns
 * DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_OK.
 *
 * @param value  The bytes of the string, or NULL (which is not valid).
 * @param length The number of bytes.
 */
bool deutschland_krankenversichertennummer_is_valid_n(const char *value, size_t length);

/**
 * Writes the form that is validated and stored. The identifier with its separators (space, dot,
 * dash, slash) removed; nothing else is touched. It never fails: validation, not normalization,
 * decides whether a value is acceptable. Applying it twice gives the same result as applying it
 * once.
 *
 * It behaves like snprintf: it returns the length of the whole compact form (without the NUL)
 * and, when out_size is not zero, writes as much of it as fits in out_size - 1 bytes followed by
 * a NUL. The result was cut short exactly when the return value is out_size or more; a cut may
 * fall inside a multi-byte character. Nothing is written when out_size is zero.
 *
 * @param value    A NUL-terminated string; NULL compacts to the empty string.
 * @param out      The buffer to write to; may be NULL (nothing is written).
 * @param out_size The size of out in bytes.
 * @return The length of the compact form, which may be more than out_size - 1.
 */
size_t deutschland_krankenversichertennummer_compact(const char *value, char *out, size_t out_size);

/**
 * As deutschland_krankenversichertennummer_compact(), for a string given by its bytes and length
 * rather than NUL-terminated. A NUL
 * byte in the value is kept in the compact form like any other non-separator byte, so use the
 * returned length rather than strlen on the result.
 *
 * @param value    The bytes of the string; NULL compacts to the empty string.
 * @param length   The number of bytes.
 * @param out      The buffer to write to; may be NULL (nothing is written).
 * @param out_size The size of out in bytes.
 * @return The length of the compact form, which may be more than out_size - 1.
 */
size_t deutschland_krankenversichertennummer_compact_n(const char *value, size_t length, char *out, size_t out_size);

/**
 * Validates the value as deutschland_krankenversichertennummer_validate() does and, when it is
 * valid, keeps its compact form.
 *
 * @param value A NUL-terminated string, or NULL (rejected as
 *              DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_CHARACTERS).
 * @param out   Receives the compact form when the result is
 *              DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_OK, and the empty string
 *              otherwise; NULL is rejected as DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_CHARACTERS.
 * @return The same result as deutschland_krankenversichertennummer_validate().
 */
deutschland_krankenversichertennummer_result deutschland_krankenversichertennummer_parse(const char *value, deutschland_krankenversichertennummer_value *out);

/**
 * A short lower-case description of a result, the same text as the Rust crate's Display for
 * the matching Error (and "valid" for DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_OK). It never contains
 * any part of the input.
 *
 * @param result A deutschland_krankenversichertennummer_result value.
 * @return A static string; "unknown result" for a value outside the enum.
 */
const char *deutschland_krankenversichertennummer_describe(deutschland_krankenversichertennummer_result result);

#ifdef __cplusplus
}
#endif

#endif /* DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_H */
