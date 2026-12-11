<?php

namespace Tests\Fakes;

use App\Services\Sms\SmsSender;

class FakeSmsSender implements SmsSender
{
    /** @var array<int, array{type: string, phone: string, text: string}> */
    public array $sent = [];

    public function sendOtp(string $phone, string $code, string $locale = 'en'): void
    {
        $this->sent[] = ['type' => 'otp', 'phone' => $phone, 'text' => $code];
    }

    public function sendAssistantInvite(string $phone, string $doctorName, string $locale = 'en'): void
    {
        $this->sent[] = ['type' => 'invite', 'phone' => $phone, 'text' => $doctorName];
    }

    public function lastCodeFor(string $phone): ?string
    {
        foreach (array_reverse($this->sent) as $m) {
            if ($m['type'] === 'otp' && $m['phone'] === $phone) {
                return $m['text'];
            }
        }

        return null;
    }
}
