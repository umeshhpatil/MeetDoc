<?php

namespace App\Support;

final class Phone
{
    /**
     * Normalise an Indian mobile number to E.164 (+91XXXXXXXXXX).
     * Accepts "98220 41736", "09822041736", "919822041736", "+91 98220-41736".
     * Returns null if it is not a valid Indian mobile number.
     */
    public static function normalize(?string $input): ?string
    {
        if ($input === null) {
            return null;
        }
        $digits = preg_replace('/\D+/', '', $input);

        if (strlen($digits) === 12 && str_starts_with($digits, '91')) {
            $digits = substr($digits, 2);
        } elseif (strlen($digits) === 11 && str_starts_with($digits, '0')) {
            $digits = substr($digits, 1);
        }

        // Indian mobile numbers are 10 digits starting with 6-9.
        if (! preg_match('/^[6-9]\d{9}$/', $digits)) {
            return null;
        }

        return '+91'.$digits;
    }

    /** "+919822041736" -> "+91 98220 41736" for display. */
    public static function display(string $e164): string
    {
        return substr($e164, 0, 3).' '.substr($e164, 3, 5).' '.substr($e164, 8);
    }
}
