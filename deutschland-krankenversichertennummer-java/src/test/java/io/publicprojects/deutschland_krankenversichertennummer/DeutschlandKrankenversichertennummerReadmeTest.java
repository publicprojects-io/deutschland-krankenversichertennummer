// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.deutschland_krankenversichertennummer;

import static org.junit.jupiter.api.Assertions.*;

import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;

class DeutschlandKrankenversichertennummerReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    void tutorial1() {
        String typed = "A123456780";
        if (DeutschlandKrankenversichertennummer.validate(typed).isEmpty()) {
            // Accept the value.
        }
        assertTrue(DeutschlandKrankenversichertennummer.isValid(typed));
    }

    /** README: 2. Tell the user what is wrong */
    @Test
    void tutorial2() {
        java.util.function.Function<ErrorKind, String> message = error -> switch (error) {
                case CHARACTERS -> "This number contains characters that are not allowed.";
                case LENGTH -> "This number has the wrong number of characters.";
                case CHECKSUM -> "This number looks mistyped: its check digit does not match.";
                case DATE -> "The date of birth in this number is not a real date.";
                case STRUCTURE -> "This number does not follow the issuing rules.";
        };

        Optional<ErrorKind> error = DeutschlandKrankenversichertennummer.validate("\u00a7123456780");
        assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
    }

    /** README: 3. Keep the validated value */
    @Test
    void tutorial3() {
        DeutschlandKrankenversichertennummer id = DeutschlandKrankenversichertennummer.parse("A123456780");
        assertEquals("A123456780", id.value());
        assertEquals("stored 10 characters", "stored " + id.value().length() + " characters");
    }

    /** README: 4. Normalize before storing */
    @Test
    void tutorial4() {
        assertEquals("A123456780", DeutschlandKrankenversichertennummer.compact("A123456780"));
    }

    /** README: 5. Check many values at once */
    @Test
    void tutorial5() {
        List<String> inputs = List.of("A123456780", "\u00a7123456780", "");
        List<String> accepted = inputs.stream().filter(DeutschlandKrankenversichertennummer::isValid).toList();
        assertEquals(List.of("A123456780"), accepted);

        long problems = inputs.stream().map(DeutschlandKrankenversichertennummer::validate).filter(Optional::isPresent).count();
        assertEquals(2, problems);
    }

    /** README: 6. Catch an invalid value */
    @Test
    void tutorial6() {
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> DeutschlandKrankenversichertennummer.parse("\u00a7123456780"));
        assertEquals(ErrorKind.CHARACTERS, thrown.kind());
        assertTrue(DeutschlandKrankenversichertennummer.tryParse("\u00a7123456780").isEmpty());
    }
}
