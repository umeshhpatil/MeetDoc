<?php

namespace App\Services\Sms;

use Illuminate\Support\Facades\Http;
use RuntimeException;

/**
 * Sends SMS through MSG91's Flow API with DLT-approved templates.
 * The code is generated and checked by our server (otp_codes table); MSG91
 * only delivers it. Template variables are named in the MSG91 dashboard;
 * this assumes "otp" for the code and "doctor" for the doctor's name.
 *
 * Templates per language (Hindi, Marathi) are a later step: each needs its
 * own DLT approval, then its own template id here.
 */
class Msg91SmsSender implements SmsSender
{
    private const FLOW_URL = 'https://control.msg91.com/api/v5/flow';

    public function __construct(
        private readonly string $authKey,
        private readonly ?string $otpTemplateId,
        private readonly ?string $inviteTemplateId,
    ) {}

    public function sendOtp(string $phone, string $code, string $locale = 'en'): void
    {
        $this->flow($this->otpTemplateId, $phone, ['otp' => $code]);
    }

    public function sendAssistantInvite(string $phone, string $doctorName, string $locale = 'en'): void
    {
        $this->flow($this->inviteTemplateId, $phone, ['doctor' => $doctorName]);
    }

    private function flow(?string $templateId, string $phone, array $vars): void
    {
        if (! $templateId) {
            throw new RuntimeException('MSG91 template id is not configured.');
        }

        Http::withHeaders(['authkey' => $this->authKey])
            ->acceptJson()
            ->timeout(10)
            ->retry(2, 500, throw: false)
            ->post(self::FLOW_URL, [
                'template_id' => $templateId,
                'short_url' => '0',
                'recipients' => [
                    ['mobiles' => ltrim($phone, '+')] + $vars,
                ],
            ])
            ->throw();
    }
}
