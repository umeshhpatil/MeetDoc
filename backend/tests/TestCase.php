<?php

namespace Tests;

use App\Services\Sms\SmsSender;
use App\Support\Phone;
use Illuminate\Foundation\Testing\TestCase as BaseTestCase;
use Tests\Fakes\FakeSmsSender;

abstract class TestCase extends BaseTestCase
{
    protected FakeSmsSender $sms;

    protected function setUp(): void
    {
        parent::setUp();
        $this->sms = new FakeSmsSender;
        $this->app->instance(SmsSender::class, $this->sms);
    }

    /** Request a code and log in; returns the JSON response body. */
    protected function login(string $phone, array $extra = []): array
    {
        $this->postJson('/api/auth/otp/send', ['phone' => $phone])->assertOk();
        $code = $this->sms->lastCodeFor(Phone::normalize($phone));

        return $this->postJson('/api/auth/otp/verify', ['phone' => $phone, 'code' => $code] + $extra)
            ->assertOk()->json();
    }
}
