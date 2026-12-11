<?php

namespace App\Services\Sms;

use Illuminate\Support\Facades\Log;

/** Development driver: writes messages to the log instead of sending them. */
class LogSmsSender implements SmsSender
{
    public function sendOtp(string $phone, string $code, string $locale = 'en'): void
    {
        Log::info("[sms] OTP for {$phone}: {$code}");
    }

    public function sendAssistantInvite(string $phone, string $doctorName, string $locale = 'en'): void
    {
        Log::info("[sms] Assistant invite to {$phone} from {$doctorName}");
    }
}
