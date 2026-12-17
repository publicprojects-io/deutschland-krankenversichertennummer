/*
 * deutschland_krankenversichertennummer.c: the Health Insurance Number (KVNR) (Germany) validator.
 *
 * The C twin of the Rust crate deutschland-krankenversichertennummer; the public API is documented
 * in include/deutschland_krankenversichertennummer.h and
 * the contract in spec/index.md. Every helper here is static: the only visible symbols are the
 * deutschland_krankenversichertennummer_ functions declared in the header.
 */
#include "deutschland_krankenversichertennummer.h"

#include <stdint.h>
#include <stdlib.h>
#include <string.h>

/* The size of the stack buffer validation compacts into. A longer compact form (far longer
 * than any identifier) is built on the heap, so that the answer is the Rust crate's for every
 * input, however long. */
#define COMPACT_STACK_BUFFER 256

/* ---------------------------------------------------------------------------------------------
 * Private helpers. Each identifier library carries its own copy of the helpers it uses, so the
 * libraries share no code and have no dependencies. */

/* Writes byte c at position at of a compact form being built in out (out_size bytes), when it
 * fits with room left for the terminating NUL; otherwise does nothing. Every compact function
 * writes through emit, so a short buffer is never overrun, and returns the full length. */
static void emit(char *out, size_t out_size, size_t at, char c) {
    if (out != NULL && at + 1 < out_size) {
        out[at] = c;
    }
}

/* The identifier (length bytes) with its separators (space, dot, dash, slash) removed; nothing
 * else is touched. Writes what fits into out (see emit) and returns the full length. */
static size_t strip_separators(const char *value, size_t length, char *out, size_t out_size) {
    size_t len = 0;
    for (size_t i = 0; i < length; i++) {
        char c = value[i];
        if (c != ' ' && c != '.' && c != '-' && c != '/') {
            emit(out, out_size, len++, c);
        }
    }
    return len;
}

/* True when byte c is an ASCII digit. */
static bool is_digit(char c) {
    return c >= '0' && c <= '9';
}

/* True when byte c is an ASCII upper-case letter. */
static bool is_upper_letter(char c) {
    return c >= 'A' && c <= 'Z';
}

/* True when s (n bytes) is non-empty and every byte is an ASCII digit. */
static bool is_digits(const char *s, size_t n) {
    if (n == 0) {
        return false;
    }
    for (size_t i = 0; i < n; i++) {
        if (!is_digit(s[i])) {
            return false;
        }
    }
    return true;
}

/* True when s (n bytes) is non-empty and every byte is an ASCII digit or upper-case letter. */
static bool is_upper_alnum(const char *s, size_t n) {
    if (n == 0) {
        return false;
    }
    for (size_t i = 0; i < n; i++) {
        if (!is_digit(s[i]) && !is_upper_letter(s[i])) {
            return false;
        }
    }
    return true;
}

/* The value of each byte of an all-digit string s (n bytes), written to d (n entries). */
static void digits_of(const char *s, size_t n, uint32_t *d) {
    for (size_t i = 0; i < n; i++) {
        d[i] = (uint32_t)(unsigned char)((unsigned char)s[i] - '0');
    }
}

/* ---------------------------------------------------------------------------------------------
 * The compact form, built into a caller's buffer. */

static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size);

/* The compact form of value (length bytes) as a NUL-terminated string of *len bytes: in buf
 * (buf_size bytes) when it fits, otherwise in a new heap block that the caller frees. NULL only
 * when that heap allocation fails. */
static char *compact_view(const char *value, size_t length, char *buf, size_t buf_size, size_t *len) {
    size_t n = compact_unchecked(value, length, buf, buf_size);
    *len = n;
    if (n < buf_size) {
        buf[n] = '\0';
        return buf;
    }
    char *heap = malloc(n + 1);
    if (heap == NULL) {
        return NULL;
    }
    (void)compact_unchecked(value, length, heap, n + 1);
    heap[n] = '\0';
    return heap;
}

/* ---------------------------------------------------------------------------------------------
 * The validator. It receives the compact form (s, n bytes; s[n] is NUL) and applies the
 * scheme's rules in order, returning the first rule broken, or
 * DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_OK when every rule passes. It
 * returns exactly what the Rust crate's validator returns for the same input. */

static deutschland_krankenversichertennummer_result validate_compact(const char *s, size_t n) {
    // Only digits and upper-case letters may appear (else Characters).
    if (!is_upper_alnum(s, n)) {
        return DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_CHARACTERS;
    }
    // Always ten characters (else Length).
    if (n != 10) {
        return DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_LENGTH;
    }
    // Layout: position 1 a letter, positions 2-9 the serial, position 10 the check digit.
    // A letter elsewhere or a digit in front is Structure.
    if (!is_upper_letter(s[0]) || !is_digits(s + 1, n - 1)) {
        return DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_STRUCTURE;
    }
    // The letter's place in the alphabet, 1 (A) to 26 (Z).
    uint32_t position = (uint32_t)((unsigned char)s[0] - 'A' + 1);
    // Write that place as two digits (A becomes 0 1, Z becomes 2 6) ...
    uint32_t digits[10];
    digits[0] = position / 10;
    digits[1] = position % 10;
    // ... followed by the eight serial digits, giving the ten digits that are checked.
    digits_of(s + 1, 8, digits + 2);
    // Multiply the ten digits by 1, 2, 1, 2, ... and add the digits of each product (so a
    // doubled 7 = 14 contributes 1 + 4 = 5), as in the Luhn scheme.
    uint32_t sum = 0;
    for (size_t i = 0; i < 10; i++) {
        uint32_t product = digits[i] * (i % 2 == 0 ? 1u : 2u);
        sum += product / 10 + product % 10;
    }
    // The last digit of the sum is the check digit in position 10 (else Checksum).
    return sum % 10 == (uint32_t)((unsigned char)s[9] - '0') ? DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_OK : DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_CHECKSUM;
}

/* Removes separators; see the public compact function. */
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    return strip_separators(value, length, out, out_size);
}

/* ---------------------------------------------------------------------------------------------
 * The public API. */

deutschland_krankenversichertennummer_result deutschland_krankenversichertennummer_validate(const char *value) {
    if (value == NULL) {
        return DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_CHARACTERS;
    }
    return deutschland_krankenversichertennummer_validate_n(value, strlen(value));
}

deutschland_krankenversichertennummer_result deutschland_krankenversichertennummer_validate_n(const char *value, size_t length) {
    if (value == NULL) {
        return DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_CHARACTERS;
    }
    /* Separators are removed first, then the identifier's own rules run on what remains. */
    char buf[COMPACT_STACK_BUFFER];
    size_t n;
    char *s = compact_view(value, length, buf, sizeof buf, &n);
    if (s == NULL) {
        /* Only a compact form of COMPACT_STACK_BUFFER bytes or more reaches the heap, and no
         * identifier is that long. */
        return DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_LENGTH;
    }
    deutschland_krankenversichertennummer_result result = validate_compact(s, n);
    if (s != buf) {
        free(s);
    }
    return result;
}

bool deutschland_krankenversichertennummer_is_valid(const char *value) {
    return deutschland_krankenversichertennummer_validate(value) == DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_OK;
}

bool deutschland_krankenversichertennummer_is_valid_n(const char *value, size_t length) {
    return deutschland_krankenversichertennummer_validate_n(value, length) == DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_OK;
}

size_t deutschland_krankenversichertennummer_compact(const char *value, char *out, size_t out_size) {
    return deutschland_krankenversichertennummer_compact_n(value, value == NULL ? 0 : strlen(value), out, out_size);
}

size_t deutschland_krankenversichertennummer_compact_n(const char *value, size_t length, char *out, size_t out_size) {
    if (out == NULL) {
        out_size = 0;
    }
    size_t n = value == NULL ? 0 : compact_unchecked(value, length, out, out_size);
    if (out_size > 0) {
        out[n < out_size ? n : out_size - 1] = '\0';
    }
    return n;
}

deutschland_krankenversichertennummer_result deutschland_krankenversichertennummer_parse(const char *value, deutschland_krankenversichertennummer_value *out) {
    if (out == NULL) {
        return DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_CHARACTERS;
    }
    out->compact[0] = '\0';
    deutschland_krankenversichertennummer_result result = deutschland_krankenversichertennummer_validate(value);
    if (result != DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_OK) {
        return result;
    }
    if (deutschland_krankenversichertennummer_compact(value, out->compact, sizeof out->compact) >= sizeof out->compact) {
        /* Unreachable: no valid compact form is that long. */
        out->compact[0] = '\0';
        return DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_LENGTH;
    }
    return DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_OK;
}

const char *deutschland_krankenversichertennummer_describe(deutschland_krankenversichertennummer_result result) {
    switch (result) {
    case DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_OK:
        return "valid";
    case DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_CHARACTERS:
        return "characters that cannot appear in this identifier";
    case DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_LENGTH:
        return "the wrong number of characters";
    case DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_CHECKSUM:
        return "the check digit or check letter does not match";
    case DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_DATE:
        return "an embedded date that is not a real calendar date";
    case DEUTSCHLAND_KRANKENVERSICHERTENNUMMER_STRUCTURE:
        return "a structural rule of the scheme is broken";
    }
    return "unknown result";
}
