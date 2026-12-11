<?php

namespace App\Services\Sms;

interface SmsSender
{
    /** Send a login code. $phone is E.164 (+91...). */
    public function sendOtp(string $phone, string $code, string $locale = 'en'): void;

    /** Tell an assistant a doctor added them, with the web link to log in. */
    public function sendAssistantInvite(string $phone, string $doctorName, string $locale = 'en'): void;
}
