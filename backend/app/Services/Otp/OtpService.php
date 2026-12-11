<?php

namespace App\Services\Otp;

use App\Models\OtpCode;
use App\Services\Sms\SmsSender;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\RateLimiter;

/**
 * Phone OTP rules from MeetDoc-MVP.md section 10:
 * 6 digits, hashed, valid 5 minutes, single use, max 5 verify attempts;
 * send limits of 1/minute and 5/hour per phone and 20/hour per IP.
 */
class OtpService
{
    public const TTL_MINUTES = 5;

    public const MAX_ATTEMPTS = 5;

    public function __construct(private readonly SmsSender $sms) {}

    /**
     * @return int|null seconds to wait if rate limited, otherwise null (sent)
     */
    public function send(string $phone, string $ip, string $locale = 'en'): ?int
    {
        $limits = [
            ["otp:phone-minute:{$phone}", 1, 60],
            ["otp:phone-hour:{$phone}", 5, 3600],
            ["otp:ip-hour:{$ip}", 20, 3600],
        ];
        foreach ($limits as [$key, $max]) {
            if (RateLimiter::tooManyAttempts($key, $max)) {
                return RateLimiter::availableIn($key);
            }
        }
        foreach ($limits as [$key, , $decay]) {
            RateLimiter::hit($key, $decay);
        }

        $code = str_pad((string) random_int(0, 999999), 6, '0', STR_PAD_LEFT);

        DB::transaction(function () use ($phone, $code) {
            // Only the newest code works.
            OtpCode::where('phone', $phone)->whereNull('consumed_at')
                ->update(['consumed_at' => now()]);
            OtpCode::create([
                'phone' => $phone,
                'code_hash' => $this->hash($phone, $code),
                'expires_at' => now()->addMinutes(self::TTL_MINUTES),
            ]);
        });

        $this->sms->sendOtp($phone, $code, $locale);

        return null;
    }

    /** True if the code is right; uses the code up. */
    public function verify(string $phone, string $code): bool
    {
        return DB::transaction(function () use ($phone, $code) {
            $otp = OtpCode::where('phone', $phone)
                ->whereNull('consumed_at')
                ->where('expires_at', '>', now())
                ->latest('id')
                ->lockForUpdate()
                ->first();

            if (! $otp || $otp->attempts >= self::MAX_ATTEMPTS) {
                return false;
            }

            $otp->increment('attempts');

            if (! hash_equals($otp->code_hash, $this->hash($phone, $code))) {
                return false;
            }

            $otp->update(['consumed_at' => now()]);

            return true;
        });
    }

    /** HMAC with the app key, tied to the phone so hashes can't be swapped. */
    private function hash(string $phone, string $code): string
    {
        return hash_hmac('sha256', "{$phone}|{$code}", (string) config('app.key'));
    }
}
