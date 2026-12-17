<?php

declare(strict_types=1);

namespace PublicProjects\DeutschlandKrankenversichertennummer;

use JsonSerializable;
use Stringable;

/**
 * A Health Insurance Number (KVNR) (Germany) that has passed validate(), held in its compact form,
 * together with the static methods that validate one.
 *
 * Krankenversichertennummer (KVNR) (Deutschland). An upper-case letter, eight digits and a check
 * digit. The letter is read as its two-digit place in the alphabet (A is 01), the ten digits are
 * multiplied by 1 2 1 2 ..., each product's digits are added, and the sum modulo 10 is the check
 * digit.
 *
 * The constructor is private: the only ways to make a value are parse() and tryParse(), and both
 * validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * This package is the PHP twin of the Rust crate deutschland-krankenversichertennummer: same rules,
 * same error kinds, same worked examples. The contract is in spec/index.md.
 *
 * ```php
 * DeutschlandKrankenversichertennummer::validate('A123456780'); // null
 * DeutschlandKrankenversichertennummer::parse('A123456780')->value(); // 'A123456780'
 * ```
 */
final class DeutschlandKrankenversichertennummer implements JsonSerializable, Stringable
{
    private function __construct(private readonly string $value)
    {
    }

    /**
     * Validates a Health Insurance Number (KVNR) (Germany). The value is first reduced to its
     * compact() form; the rules then run in order and the first one broken is returned. The errors
     * this identifier can report, in that order:
     *
     * - ErrorKind::Characters: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
     * - ErrorKind::Length: too few or too many characters once separators are removed.
     * - ErrorKind::Structure: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
     * - ErrorKind::Checksum: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
     *
     * @param string $value the identifier as typed or stored, with or without separators
     * @return ErrorKind|null null when every rule passes, otherwise the first rule broken. A
     *     passing value is well formed; it is not proof that the identifier was issued.
     */
    public static function validate(string $value): ?ErrorKind
    {
        // Separators are removed first, then the identifier's own rules run on what remains.
        return self::validateCompact(self::compactUnchecked($value));
    }

    /**
     * True when validate() accepts the identifier.
     *
     * @param string $value the identifier as typed or stored
     */
    public static function isValid(string $value): bool
    {
        return self::validate($value) === null;
    }

    /**
     * The identifier with its separators (space, dot, dash, slash) removed; nothing else is
     * touched.
     *
     * validate() calls this first, and DeutschlandKrankenversichertennummer stores its result. It never fails on a string:
     * validation, not normalization, decides whether a value is acceptable. Applying it twice
     * gives the same result as applying it once.
     *
     * @param string $value the identifier as typed or stored
     */
    public static function compact(string $value): string
    {
        return self::compactUnchecked($value);
    }

    /**
     * Validates the identifier and keeps its compact() form.
     *
     * @param string $value the identifier as typed or stored
     * @throws IdentifierException naming the first rule broken
     */
    public static function parse(string $value): self
    {
        $error = self::validate($value);
        if ($error !== null) {
            throw new IdentifierException($error);
        }
        return new self(self::compactUnchecked($value));
    }

    /**
     * Like parse(), but returns null instead of throwing for an invalid value.
     *
     * @param string $value the identifier as typed or stored
     */
    public static function tryParse(string $value): ?self
    {
        return self::isValid($value) ? new self(self::compactUnchecked($value)) : null;
    }

    /**
     * The identifier in its compact() form.
     */
    public function value(): string
    {
        return $this->value;
    }

    /**
     * True when $other is a DeutschlandKrankenversichertennummer holding the same compact form.
     */
    public function equals(mixed $other): bool
    {
        return $other instanceof self && $other->value === $this->value;
    }

    /**
     * The compact() form, without separators.
     */
    public function __toString(): string
    {
        return $this->value;
    }

    /**
     * The compact() form, so json_encode() writes the identifier as a string.
     */
    public function jsonSerialize(): string
    {
        return $this->value;
    }

    // -----------------------------------------------------------------------------------------
    // The validator. It receives the compact form and applies the scheme's rules in order,
    // returning the first rule broken, or null when every rule passes. It returns exactly what
    // the Rust crate's validator returns for the same input.

    private static function validateCompact(string $s): ?ErrorKind
    {
        // Only digits and upper-case letters may appear (else Characters).
        if (!self::isUpperAlnum($s)) {
            return ErrorKind::Characters;
        }
        // Always ten characters (else Length).
        if (strlen($s) !== 10) {
            return ErrorKind::Length;
        }
        // Layout: position 1 a letter, positions 2-9 the serial, position 10 the check digit.
        // A letter elsewhere or a digit in front is Structure.
        if (!self::isUpper($s[0]) || !self::isDigits(substr($s, 1))) {
            return ErrorKind::Structure;
        }
        // The letter's place in the alphabet, 1 (A) to 26 (Z).
        $position = ord($s[0]) - 0x41 + 1;
        // Write that place as two digits (A becomes 0 1, Z becomes 2 6) ...
        $digits = [intdiv($position, 10), $position % 10];
        // ... followed by the eight serial digits, giving the ten digits that are checked.
        $digits = array_merge($digits, self::digitsOf(substr($s, 1, 8)));
        // Multiply the ten digits by 1, 2, 1, 2, ... and add the digits of each product (so a
        // doubled 7 = 14 contributes 1 + 4 = 5), as in the Luhn scheme.
        $sum = 0;
        foreach ($digits as $i => $n) {
            $product = $n * ($i % 2 === 0 ? 1 : 2);
            $sum += intdiv($product, 10) + $product % 10;
        }
        // The last digit of the sum is the check digit in position 10 (else Checksum).
        return $sum % 10 === ord($s[9]) - 0x30 ? null : ErrorKind::Checksum;
    }

    /**
     * Separators removed; see compact().
     */
    private static function compactUnchecked(string $value): string
    {
        return self::stripSeparators($value);
    }

    // -----------------------------------------------------------------------------------------
    // Private helpers. Each identifier package carries its own copy of the helpers it uses, so
    // the packages share no code and have no dependencies.

    /**
     * The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
     */
    private static function stripSeparators(string $value): string
    {
        return str_replace([' ', '.', '-', '/'], '', $value);
    }

    /**
     * True when $s is non-empty and every byte is an ASCII digit.
     */
    private static function isDigits(string $s): bool
    {
        $n = strlen($s);
        if ($n === 0) {
            return false;
        }
        for ($i = 0; $i < $n; $i++) {
            $b = ord($s[$i]);
            if ($b < 0x30 || $b > 0x39) {
                return false;
            }
        }
        return true;
    }

    /**
     * True when $s is non-empty and every byte is an ASCII upper-case letter.
     */
    private static function isUpper(string $s): bool
    {
        $n = strlen($s);
        if ($n === 0) {
            return false;
        }
        for ($i = 0; $i < $n; $i++) {
            $b = ord($s[$i]);
            if ($b < 0x41 || $b > 0x5A) {
                return false;
            }
        }
        return true;
    }

    /**
     * True when $s is non-empty and every byte is an ASCII digit or upper-case letter.
     */
    private static function isUpperAlnum(string $s): bool
    {
        $n = strlen($s);
        if ($n === 0) {
            return false;
        }
        for ($i = 0; $i < $n; $i++) {
            $b = ord($s[$i]);
            if (!(($b >= 0x30 && $b <= 0x39) || ($b >= 0x41 && $b <= 0x5A))) {
                return false;
            }
        }
        return true;
    }

    /**
     * The value of each byte of an all-digit string (any other byte wraps as Rust's u8 does).
     *
     * @return list<int>
     */
    private static function digitsOf(string $s): array
    {
        $digits = [];
        $n = strlen($s);
        for ($i = 0; $i < $n; $i++) {
            $digits[] = (ord($s[$i]) - 0x30) & 0xFF;
        }
        return $digits;
    }
}
