package io.publicprojects.deutschland_krankenversichertennummer

/**
 * A Health Insurance Number (KVNR) (Germany) that has passed validate, held in its compact form;
 * its companion object holds the functions that validate one.
 *
 * Lifelong federal health-insurance identifier: one random uppercase letter followed by eight
 * random digits and a Luhn check digit, carried on the electronic health card (elektronische
 * Gesundheitskarte, eGK).
 *
 * An upper-case letter, eight digits and a check digit. The letter is read as its two-digit place
 * in the alphabet (A is 01), the ten digits are multiplied by 1 2 1 2 ..., each product's digits
 * are added, and the sum modulo 10 is the check digit.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate `deutschland-krankenversichertennummer`: same
 * rules, same error kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * DeutschlandKrankenversichertennummer.validate("A123456780") // null
 * DeutschlandKrankenversichertennummer.parse("A123456780").value // "A123456780"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class DeutschlandKrankenversichertennummer private constructor(val value: String) : Comparable<DeutschlandKrankenversichertennummer> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is DeutschlandKrankenversichertennummer && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: DeutschlandKrankenversichertennummer): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a Health Insurance Number (KVNR) (Germany). The value is first
         * reduced to its [compact] form; the rules then run in order and the first one broken is
         * returned. The errors this identifier can report, in that order:
         *
         * - [ErrorKind.CHARACTERS]: a character outside the identifier's alphabet, such as a letter
         *   where only digits belong, a lower-case letter, or a symbol.
         * - [ErrorKind.LENGTH]: too few or too many characters once separators are removed.
         * - [ErrorKind.STRUCTURE]: a rule of the scheme is broken, such as an unassigned prefix, a
         *   reserved block, a region code that does not exist, or a serial that is never issued.
         * - [ErrorKind.CHECKSUM]: the check digit or check letter does not match the rest of the
         *   number, which usually means a typing mistake.
         *
         * @param value the identifier as typed or stored, with or without separators
         * @return null when every rule passes, otherwise the first rule broken. A passing value is
         *     well formed; it is not proof that the identifier was issued.
         */
        @JvmStatic
        fun validate(value: String): ErrorKind? =
            // Separators are removed first, then the identifier's own rules run on what remains.
            validateCompact(compactUnchecked(value))

        /**
         * True when [validate] accepts the identifier.
         *
         * @param value the identifier as typed or stored
         */
        @JvmStatic
        fun isValid(value: String): Boolean = validate(value) == null

        /**
         * The identifier with its separators (space, dot, dash, slash) removed; nothing else is
         * touched.
         *
         * [validate] calls this first, and [DeutschlandKrankenversichertennummer] stores its
         * result. It never fails on a string: validation, not normalization, decides whether a
         * value is acceptable. Applying it twice gives the same result as applying it once.
         *
         * @param value the identifier as typed or stored
         * @return the compact form
         */
        @JvmStatic
        fun compact(value: String): String = compactUnchecked(value)

        /**
         * Validates the identifier and keeps its [compact] form.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier
         * @throws IdentifierException naming the first rule broken
         */
        @JvmStatic
        fun parse(value: String): DeutschlandKrankenversichertennummer {
            validate(value)?.let { throw IdentifierException(it) }
            return DeutschlandKrankenversichertennummer(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): DeutschlandKrankenversichertennummer? = if (isValid(value)) DeutschlandKrankenversichertennummer(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

        private fun validateCompact(s: String): ErrorKind? {
            // Only digits and upper-case letters may appear (else CHARACTERS).
            if (!isUpperAlnum(s)) {
                return ErrorKind.CHARACTERS
            }
            // Always ten characters (else LENGTH).
            if (s.length != 10) {
                return ErrorKind.LENGTH
            }
            // Layout: position 1 a letter, positions 2-9 the serial, position 10 the check digit.
            // A letter elsewhere or a digit in front is STRUCTURE.
            if (!isUpper(s.substring(0, 1)) || !isDigits(s.substring(1))) {
                return ErrorKind.STRUCTURE
            }
            // The letter's place in the alphabet, 1 (A) to 26 (Z).
            val position = s[0] - 'A' + 1
            // Write that place as two digits (A becomes 0 1, Z becomes 2 6) ...
            val digits = IntArray(10)
            digits[0] = position / 10
            digits[1] = position % 10
            // ... followed by the eight serial digits, giving the ten digits that are checked.
            digitsOf(s.substring(1, 9)).copyInto(digits, 2)
            // Multiply the ten digits by 1, 2, 1, 2, ... and add the digits of each product (so a
            // doubled 7 = 14 contributes 1 + 4 = 5), as in the Luhn scheme.
            var sum = 0
            for (i in digits.indices) {
                val product = digits[i] * (if (i % 2 == 0) 1 else 2)
                sum += product / 10 + product % 10
            }
            // The last digit of the sum is the check digit in position 10 (else CHECKSUM).
            return if (sum % 10 == s[9] - '0') null else ErrorKind.CHECKSUM
        }

        /** Separators removed; see [compact]. */
        private fun compactUnchecked(value: String): String = stripSeparators(value)
    }
}

// ---------------------------------------------------------------------------------------------
// Private helpers. Each identifier package carries its own copy of the helpers it uses, so the
// packages share no code and have no dependencies beyond the Kotlin standard library.

/** The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched. */
private fun stripSeparators(value: String): String =
    value.filter { it != ' ' && it != '.' && it != '-' && it != '/' }

/** True when [s] is non-empty and every character is an ASCII digit. */
private fun isDigits(s: String): Boolean = s.isNotEmpty() && s.all { it in '0'..'9' }

/** True when [s] is non-empty and every character is an ASCII upper-case letter. */
private fun isUpper(s: String): Boolean = s.isNotEmpty() && s.all { it in 'A'..'Z' }

/** True when [s] is non-empty and every character is an ASCII digit or upper-case letter. */
private fun isUpperAlnum(s: String): Boolean =
    s.isNotEmpty() && s.all { it in '0'..'9' || it in 'A'..'Z' }

/** The value of each character of an all-digit string. */
private fun digitsOf(s: String): IntArray = IntArray(s.length) { s[it] - '0' }
