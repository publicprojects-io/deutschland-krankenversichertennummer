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
 * ```js
 * import { validate, DeutschlandKrankenversichertennummer } from "@publicprojects/deutschland-krankenversichertennummer-with-javascript";
 *
 * validate("A123456780"); // { valid: true }
 * DeutschlandKrankenversichertennummer.parse("A123456780").value; // "A123456780"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `deutschland-krankenversichertennummer`:
 * same rules, same error
 * kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * @packageDocumentation
 */

/**
 * The rule an identifier broke. The kinds are the same in every identifier package of this
 * family, and match the Rust crates' `Error` variants.
 */
export type ErrorKind = "Characters" | "Length" | "Checksum" | "Date" | "Structure";

/** The result of {@link validate}: valid, or invalid with the first rule broken. */
export type ValidationResult =
    | { readonly valid: true }
    | { readonly valid: false; readonly error: ErrorKind };

/**
 * A short lower-case description of each {@link ErrorKind}, the same text as the Rust crate's
 * `Display`. It never contains any part of the input.
 */
export declare const ERROR_MESSAGES: {
    readonly Characters: "characters that cannot appear in this identifier";
    readonly Length: "the wrong number of characters";
    readonly Checksum: "the check digit or check letter does not match";
    readonly Date: "an embedded date that is not a real calendar date";
    readonly Structure: "a structural rule of the scheme is broken";
};

/**
 * Thrown by {@link DeutschlandKrankenversichertennummer.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 */
export declare class IdentifierError extends Error {
    /** The rule the value broke. */
    readonly kind: ErrorKind;
    /** @param kind - The rule the value broke. */
    constructor(kind: ErrorKind);
}

/**
 * Validates a Health Insurance Number (KVNR) (Germany): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("A123456780"); // { valid: true }
 * validate("§123456780"); // { valid: false, error: "Characters" }
 * ```
 */
export declare function validate(value: string): ValidationResult;

/**
 * True when {@link validate} accepts the identifier.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 */
export declare function isValid(value: string): boolean;

/**
 * The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * compact("A123456780"); // "A123456780"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Health Insurance Number (KVNR) (Germany) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link DeutschlandKrankenversichertennummer.parse} or {@link DeutschlandKrankenversichertennummer.tryParse}.
 */
export declare class DeutschlandKrankenversichertennummer {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): DeutschlandKrankenversichertennummer;
    /**
     * Like {@link DeutschlandKrankenversichertennummer.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): DeutschlandKrankenversichertennummer | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
