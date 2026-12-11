<?php

namespace Tests\Unit;

use App\Support\Phone;
use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;

class PhoneTest extends TestCase
{
    public static function valid(): array
    {
        return [
            ['9822041736'], ['98220 41736'], ['09822041736'], ['919822041736'],
            ['+91 98220-41736'], ['+919822041736'],
        ];
    }

    #[DataProvider('valid')]
    public function test_normalises_indian_mobiles(string $input): void
    {
        $this->assertSame('+919822041736', Phone::normalize($input));
    }

    public function test_rejects_non_mobiles(): void
    {
        foreach (['12345', '5822041736', '98220417361', '+1 415 555 0100', ''] as $bad) {
            $this->assertNull(Phone::normalize($bad), $bad);
        }
    }

    public function test_display(): void
    {
        $this->assertSame('+91 98220 41736', Phone::display('+919822041736'));
    }
}
