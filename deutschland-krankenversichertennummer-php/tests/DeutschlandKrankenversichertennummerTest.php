<?php

declare(strict_types=1);

namespace PublicProjects\DeutschlandKrankenversichertennummer\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\DeutschlandKrankenversichertennummer\ErrorKind;
use PublicProjects\DeutschlandKrankenversichertennummer\IdentifierException;
use PublicProjects\DeutschlandKrankenversichertennummer\DeutschlandKrankenversichertennummer;

final class DeutschlandKrankenversichertennummerTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['A123456780', null],
            ['A123456781', ErrorKind::Checksum],
            ['A12345678', ErrorKind::Length],
            ['0123456780', ErrorKind::Structure],
            ['§123456780', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, DeutschlandKrankenversichertennummer::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('A123456780', null);
        self::assertTrue(DeutschlandKrankenversichertennummer::isValid('A123456780'));
        $id = DeutschlandKrankenversichertennummer::parse('A123456780');
        self::assertSame(DeutschlandKrankenversichertennummer::compact('A123456780'), $id->value());
        self::assertSame('A123456780', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = DeutschlandKrankenversichertennummer::tryParse('A123456780');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(DeutschlandKrankenversichertennummer::parse(DeutschlandKrankenversichertennummer::compact('A123456780'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"A123456780"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, DeutschlandKrankenversichertennummer::isValid($value));
        if ($expected === null) {
            self::assertSame(DeutschlandKrankenversichertennummer::compact($value), DeutschlandKrankenversichertennummer::parse($value)->value());
        } else {
            try {
                DeutschlandKrankenversichertennummer::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(DeutschlandKrankenversichertennummer::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = DeutschlandKrankenversichertennummer::compact($value);
        self::assertSame($once, DeutschlandKrankenversichertennummer::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', 'A123456780', -1, PREG_SPLIT_NO_EMPTY);
        self::assertIsArray($chars);
        $n = count($chars);
        $values = [];
        for ($i = 0; $i < $n; $i++) {
            foreach (['é', '€', '𝟘', "\0", 'a', 'Z', '-', ' '] as $replacement) {
                $copy = $chars;
                $copy[$i] = $replacement;
                $values[] = implode('', $copy);
            }
        }
        for ($i = 0; $i + 1 < $n; $i++) {
            foreach (['é', 'ß', 'Ñ', '𝟘'] as $replacement) {
                $values[] = implode('', array_slice($chars, 0, $i)) . $replacement . implode('', array_slice($chars, $i + 2));
            }
        }
        for ($k = 0; $k < 40; $k++) {
            foreach (['0', '9', 'A', 'é', '€', '§'] as $c) {
                $values[] = str_repeat($c, $k);
            }
        }
        // Invalid UTF-8 is a PHP string too.
        $values[] = "\xff\xfe";
        foreach ($values as $value) {
            $result = DeutschlandKrankenversichertennummer::validate($value);
            self::assertSame($result === null, DeutschlandKrankenversichertennummer::isValid($value));
            $once = DeutschlandKrankenversichertennummer::compact($value);
            self::assertSame($once, DeutschlandKrankenversichertennummer::compact($once));
            self::assertSame($result, DeutschlandKrankenversichertennummer::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§123456780', ErrorKind::Characters);
        try {
            DeutschlandKrankenversichertennummer::parse('§123456780');
            self::fail('parse accepted an invalid value');
        } catch (IdentifierException $e) {
            self::assertSame(ErrorKind::Characters, $e->kind());
            self::assertSame(ErrorKind::Characters->description(), $e->getMessage());
            self::assertStringNotContainsString('§', $e->getMessage());
        }
        self::assertSame('the check digit or check letter does not match', ErrorKind::Checksum->description());
        self::assertSame(
            [ErrorKind::Characters, ErrorKind::Length, ErrorKind::Checksum, ErrorKind::Date, ErrorKind::Structure],
            ErrorKind::cases(),
        );
        foreach (ErrorKind::cases() as $kind) {
            self::assertSame($kind->name, $kind->value);
        }
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    public function testCoversWorkedCases(): void
    {
        $this->expect('0123456780', ErrorKind::Structure);
    }
}
