/**
 * Validate the Health Insurance Number (KVNR) of Germany (Krankenversichertennummer (KVNR)).
 *
 * <p>Lifelong federal health-insurance identifier: one random uppercase letter followed by eight
 * random digits and a Luhn check digit, carried on the electronic health card (elektronische
 * Gesundheitskarte, eGK).
 *
 * <p>An upper-case letter, eight digits and a check digit. The letter is read as its two-digit place
 * in the alphabet (A is 01), the ten digits are multiplied by 1 2 1 2 ..., each product's digits
 * are added, and the sum modulo 10 is the check digit.
 *
 * <p>The rules are tried in order and the first one broken is reported:
 *
 * <ul>
 *   <li>{@link ErrorKind#CHARACTERS}: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.</li>
 *   <li>{@link ErrorKind#LENGTH}: too few or too many characters once separators are removed.</li>
 *   <li>{@link ErrorKind#STRUCTURE}: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.</li>
 *   <li>{@link ErrorKind#CHECKSUM}: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.</li>
 * </ul>
 *
 * <p>Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A
 * value that passes is well formed; it does not prove that the identifier was issued.
 *
 * <p>This package is the Java twin of the Rust crate {@code deutschland-krankenversichertennummer}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.deutschland_krankenversichertennummer;
