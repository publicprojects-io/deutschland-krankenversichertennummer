/**
 * # Health Insurance Number (KVNR) — Germany
 *
 * Validate the Health Insurance Number (KVNR) of Germany (Krankenversichertennummer (KVNR)).
 *
 * Lifelong federal health-insurance identifier: one random uppercase letter followed by eight
 * random digits and a Luhn check digit, carried on the electronic health card (elektronische
 * Gesundheitskarte, eGK).
 *
 * **Where to find it:** German electronic health insurance card (eGK), insurer correspondence, and
 * prescriptions.
 *
 * | | |
 * |---|---|
 * | Country | Germany (Deutschland), ISO 3166 code `DE` |
 * | Identifier | Health Insurance Number (KVNR) |
 * | Native name | Krankenversichertennummer (KVNR) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * a random capital letter followed by eight random digits and a Luhn check digit.
 *
 * ## Validation rules
 *
 * An upper-case letter, eight digits and a check digit. The letter is read as its two-digit place
 * in the alphabet (A is 01), the ten digits are multiplied by 1 2 1 2 ..., each product's digits
 * are added, and the sum modulo 10 is the check digit.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Structure"`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
 * - `"Checksum"`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * ## Example
 *
 * ```ts
 * import { validate, DeutschlandKrankenversichertennummer } from "@publicprojects/deutschland-krankenversichertennummer-with-typescript";
 *
 * validate("A123456780"); // { valid: true }
 * DeutschlandKrankenversichertennummer.parse("A123456780").value; // "A123456780"
 * ```
 *
 * This package is the TypeScript twin of the Rust crate `deutschland-krankenversichertennummer`:
 * same rules, same error
 * kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * @packageDocumentation
 */

/**
 * The rule an identifier broke. The kinds are the same in every identifier package of this
 * family, and match the Rust crates' `Error` variants.
 *
 * - `"Characters"`: reported for a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: reported for too few or too many characters once separators are removed.
 * - `"Checksum"`: reported for the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
 * - `"Date"`: never reported by this identifier.
 * - `"Structure"`: reported for a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
 */
export type ErrorKind = "Characters" | "Length" | "Checksum" | "Date" | "Structure";

/**
 * A short lower-case description of each {@link ErrorKind}, the same text as the Rust crate's
 * `Display`. Suitable for a log line or as the basis of a user-facing message; it never contains
 * any part of the input.
 *
 * @example
 * ```ts
 * ERROR_MESSAGES.Checksum; // "the check digit or check letter does not match"
 * ```
 */
export const ERROR_MESSAGES: Readonly<Record<ErrorKind, string>> = Object.freeze({
    Characters: "characters that cannot appear in this identifier",
    Length: "the wrong number of characters",
    Checksum: "the check digit or check letter does not match",
    Date: "an embedded date that is not a real calendar date",
    Structure: "a structural rule of the scheme is broken",
});

/**
 * The result of {@link validate}: valid, or invalid with the first rule broken.
 */
export type ValidationResult =
    | { readonly valid: true }
    | { readonly valid: false; readonly error: ErrorKind };

/**
 * Thrown by {@link DeutschlandKrankenversichertennummer.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 *
 * @example
 * ```ts
 * try {
 *     DeutschlandKrankenversichertennummer.parse("§123456780");
 * } catch (error) {
 *     if (error instanceof IdentifierError) error.kind; // "Characters"
 * }
 * ```
 */
export class IdentifierError extends Error {
    /** The rule the value broke. */
    readonly kind: ErrorKind;

    /** @param kind - The rule the value broke. */
    constructor(kind: ErrorKind) {
        super(ERROR_MESSAGES[kind]);
        this.name = "IdentifierError";
        this.kind = kind;
    }
}

/** The one valid result, shared because it carries no data. */
const VALID: ValidationResult = Object.freeze({ valid: true });

/**
 * A value that is not a string is a programming error, not invalid data, so it throws.
 *
 * @throws TypeError when `value` is not a string.
 */
function requireString(value: unknown, name: string): string {
    if (typeof value !== "string") {
        throw new TypeError(`${name}: expected a string, got ${typeof value}`);
    }
    return value;
}

/**
 * Validates a Health Insurance Number (KVNR) (Germany).
 *
 * An upper-case letter, eight digits and a check digit. The letter is read as its two-digit place
 * in the alphabet (A is 01), the ten digits are multiplied by 1 2 1 2 ..., each product's digits
 * are added, and the sum modulo 10 is the check digit.
 *
 * The value is first reduced to its {@link compact} form; the rules then run in order and the
 * first one broken is returned. The errors this identifier can report, in that order:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Structure"`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
 * - `"Checksum"`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @returns `{ valid: true }`, or `{ valid: false, error }` naming the first rule broken. A
 *   valid value is well formed; it is not proof that the identifier was issued.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("A123456780"); // { valid: true }
 * validate("§123456780"); // { valid: false, error: "Characters" }
 * ```
 */
export function validate(value: string): ValidationResult {
    // Separators are removed first, then the identifier's own rules run on what remains.
    const error = validateCompact(compactUnchecked(requireString(value, "validate")));
    return error === null ? VALID : Object.freeze({ valid: false, error });
}

/**
 * True when {@link validate} accepts the identifier. Use it where only a yes or no is needed,
 * such as filtering a list; use {@link validate} when the reason matters.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * isValid("A123456780"); // true
 * isValid(""); // false
 * ```
 */
export function isValid(value: string): boolean {
    return validateCompact(compactUnchecked(requireString(value, "isValid"))) === null;
}

/**
 * The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
 *
 * {@link validate} calls this first, and {@link DeutschlandKrankenversichertennummer} stores its result. It never fails on
 * a string: validation, not normalization, decides whether a value is acceptable. Applying it
 * twice gives the same result as applying it once.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * compact("A123456780"); // "A123456780"
 * ```
 */
export function compact(value: string): string {
    return compactUnchecked(requireString(value, "compact"));
}

/**
 * A Health Insurance Number (KVNR) (Germany) that has passed {@link validate}, held in its
 * {@link compact} form.
 *
 * The constructor is private: the only ways to make one are {@link DeutschlandKrankenversichertennummer.parse} and
 * {@link DeutschlandKrankenversichertennummer.tryParse}, and both validate first, so holding a `DeutschlandKrankenversichertennummer` proves the value
 * is well formed. Two spellings of one identifier give equal values.
 *
 * @example
 * ```ts
 * const id = DeutschlandKrankenversichertennummer.parse("A123456780");
 * id.value; // "A123456780"
 * String(id); // "A123456780"
 * JSON.stringify({ id }); // "{\"id\":\"A123456780\"}"
 * ```
 */
export class DeutschlandKrankenversichertennummer {
    readonly #value: string;

    private constructor(value: string) {
        this.#value = value;
    }

    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @param value - The identifier as typed or stored.
     * @returns The validated identifier.
     * @throws {@link IdentifierError} naming the first rule broken; see {@link validate}.
     * @throws TypeError when `value` is not a string.
     *
     * @example
     * ```ts
     * DeutschlandKrankenversichertennummer.parse("A123456780").value; // "A123456780"
     * ```
     */
    static parse(value: string): DeutschlandKrankenversichertennummer {
        const normalized = compactUnchecked(requireString(value, "DeutschlandKrankenversichertennummer.parse"));
        const error = validateCompact(normalized);
        if (error !== null) throw new IdentifierError(error);
        return new DeutschlandKrankenversichertennummer(normalized);
    }

    /**
     * Like {@link DeutschlandKrankenversichertennummer.parse}, but returns `undefined` instead of throwing for an invalid
     * value.
     *
     * @param value - The identifier as typed or stored.
     * @throws TypeError when `value` is not a string.
     *
     * @example
     * ```ts
     * DeutschlandKrankenversichertennummer.tryParse("§123456780"); // undefined
     * ```
     */
    static tryParse(value: string): DeutschlandKrankenversichertennummer | undefined {
        const normalized = compactUnchecked(requireString(value, "DeutschlandKrankenversichertennummer.tryParse"));
        return validateCompact(normalized) === null ? new DeutschlandKrankenversichertennummer(normalized) : undefined;
    }

    /** The identifier in its {@link compact} form. */
    get value(): string {
        return this.#value;
    }

    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean {
        return other instanceof DeutschlandKrankenversichertennummer && this.#value === other.#value;
    }

    /** The {@link compact} form, without separators. */
    toString(): string {
        return this.#value;
    }

    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string {
        return this.#value;
    }
}

// ---------------------------------------------------------------------------------------------
// The validator. It receives the compact form and applies the scheme's rules in order,
// returning the first rule broken, or null when every rule passes. It returns exactly what the
// Rust crate's validator returns for the same input.

function validateCompact(s: string): ErrorKind | null {
    // Only digits and upper-case letters may appear (else Characters).
    if (!isUpperAlnum(s)) return "Characters";
    // Always ten characters (else Length).
    if (s.length !== 10) return "Length";
    // Layout: position 1 a letter, positions 2-9 the serial, position 10 the check digit.
    // A letter elsewhere or a digit in front is Structure.
    if (!isUpper(s.slice(0, 1)) || !isDigits(s.slice(1))) return "Structure";
    // The letter's place in the alphabet, 1 (A) to 26 (Z).
    const position = s.charCodeAt(0) - 65 + 1;
    // Write that place as two digits (A becomes 0 1, Z becomes 2 6) ...
    const digits = [Math.floor(position / 10), position % 10];
    // ... followed by the eight serial digits, giving the ten digits that are checked.
    digits.push(...digitsOf(s.slice(1, 9)));
    // Multiply the ten digits by 1, 2, 1, 2, ... and add the digits of each product (so a
    // doubled 7 = 14 contributes 1 + 4 = 5), as in the Luhn scheme.
    let sum = 0;
    digits.forEach((n, i) => {
        const product = n * (i % 2 === 0 ? 1 : 2);
        sum += Math.floor(product / 10) + (product % 10);
    });
    // The last digit of the sum is the check digit in position 10 (else Checksum).
    return sum % 10 === s.charCodeAt(9) - 48 ? null : "Checksum";
}

/** Separators removed; see the exported `compact`. */
function compactUnchecked(value: string): string {
    return stripSeparators(value);
}

// ---------------------------------------------------------------------------------------------
// Private helpers. Each identifier package carries its own copy of the helpers it uses, so the
// packages share no code and have no runtime dependencies.

/** The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched. */
function stripSeparators(value: string): string {
    return value.replace(/[ .\-/]/g, "");
}

/** True when `s` is non-empty and every character is an ASCII digit. */
function isDigits(s: string): boolean {
    return /^[0-9]+$/.test(s);
}

/** True when `s` is non-empty and every character is an ASCII upper-case letter. */
function isUpper(s: string): boolean {
    return /^[A-Z]+$/.test(s);
}

/** True when `s` is non-empty and every character is an ASCII digit or upper-case letter. */
function isUpperAlnum(s: string): boolean {
    return /^[0-9A-Z]+$/.test(s);
}

/** The value of each character of an all-digit string. */
function digitsOf(s: string): number[] {
    return Array.from(s, (c) => c.charCodeAt(0) - 48);
}
