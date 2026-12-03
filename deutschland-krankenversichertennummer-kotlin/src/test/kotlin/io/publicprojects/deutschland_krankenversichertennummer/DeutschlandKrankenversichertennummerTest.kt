package io.publicprojects.deutschland_krankenversichertennummer

import io.publicprojects.deutschland_krankenversichertennummer.DeutschlandKrankenversichertennummer.Companion.compact
import io.publicprojects.deutschland_krankenversichertennummer.DeutschlandKrankenversichertennummer.Companion.isValid
import io.publicprojects.deutschland_krankenversichertennummer.DeutschlandKrankenversichertennummer.Companion.parse
import io.publicprojects.deutschland_krankenversichertennummer.DeutschlandKrankenversichertennummer.Companion.parseOrNull
import io.publicprojects.deutschland_krankenversichertennummer.DeutschlandKrankenversichertennummer.Companion.validate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

class DeutschlandKrankenversichertennummerTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    private val worked: List<Pair<String, ErrorKind?>> = listOf(
            "A123456780" to null,
            "A123456781" to ErrorKind.CHECKSUM,
            "A12345678" to ErrorKind.LENGTH,
            "0123456780" to ErrorKind.STRUCTURE,
            "\u00a7123456780" to ErrorKind.CHARACTERS,
    )

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    private fun expect(value: String, expected: ErrorKind?) {
        assertEquals(expected, validate(value), value)
    }

    @Test
    fun exampleIsValidAndEveryConstructorAgrees() {
        expect("A123456780", null)
        assertTrue(isValid("A123456780"))
        val id = parse("A123456780")
        assertEquals(compact("A123456780"), id.value)
        assertEquals("A123456780", id.value)
        assertEquals(id.value, id.toString())
        assertEquals(id, parseOrNull("A123456780"))
        assertEquals(id.hashCode(), assertNotNull(parseOrNull("A123456780")).hashCode())
        assertEquals(0, id.compareTo(parse("A123456780")))
    }

    @Test
    fun workedExamples() {
        for ((value, expected) in worked) {
            expect(value, expected)
            assertEquals(expected == null, isValid(value), value)
            if (expected == null) {
                assertEquals(compact(value), parse(value).value, value)
            } else {
                val thrown = assertFailsWith<IdentifierException>(value) { parse(value) }
                assertEquals(expected, thrown.kind, value)
                assertNull(parseOrNull(value), value)
            }
        }
    }

    @Test
    fun compactIsIdempotent() {
        for ((value, expected) in worked) {
            val once = compact(value)
            assertEquals(once, compact(once), value)
            expect(once, expected)
        }
    }

    @Test
    fun validationIsTotal() {
        val chars = "A123456780".codePoints().toArray().map { String(Character.toChars(it)) }
        for (i in chars.indices) {
            for (replacement in listOf("\u00e9", "\u20ac", "\ud835\udfd8", "\u0000", "a", "Z", "-", " ")) {
                val value = chars.toMutableList().also { it[i] = replacement }.joinToString("")
                validate(value)
                compact(value)
            }
        }
        for (i in 0 until chars.size - 1) {
            for (replacement in listOf("\u00e9", "\u00df", "\u00d1", "\ud835\udfd8")) {
                val value = chars.subList(0, i).joinToString("") + replacement +
                    chars.subList(i + 2, chars.size).joinToString("")
                validate(value)
            }
        }
        for (n in 0 until 40) {
            for (c in listOf("0", "9", "A", "\u00e9", "\u20ac", "\u00a7")) {
                validate(c.repeat(n))
            }
        }
    }

    @Test
    fun errorsNameTheRuleAndNeverEchoTheInput() {
        expect("\u00a7123456780", ErrorKind.CHARACTERS)
        val thrown = assertFailsWith<IdentifierException> { parse("\u00a7123456780") }
        assertEquals(ErrorKind.CHARACTERS, thrown.kind)
        assertEquals(ErrorKind.CHARACTERS.description, thrown.message)
        assertFalse(assertNotNull(thrown.message).contains("\u00a7"))
        assertEquals("the check digit or check letter does not match", ErrorKind.CHECKSUM.description)
        assertEquals(
            listOf(ErrorKind.CHARACTERS, ErrorKind.LENGTH, ErrorKind.CHECKSUM, ErrorKind.DATE, ErrorKind.STRUCTURE),
            ErrorKind.entries.toList(),
        )
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    @Test
    fun coversWorkedCases() {
        expect("0123456780", ErrorKind.STRUCTURE)
    }
}
