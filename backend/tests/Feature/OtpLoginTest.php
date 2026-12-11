<?php

namespace Tests\Feature;

use App\Models\OtpCode;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\RateLimiter;
use Tests\TestCase;

class OtpLoginTest extends TestCase
{
    use RefreshDatabase;

    private const PHONE = '+919822041736';

    protected function setUp(): void
    {
        parent::setUp();
        RateLimiter::clear('otp:phone-minute:'.self::PHONE);
        RateLimiter::clear('otp:phone-hour:'.self::PHONE);
        RateLimiter::clear('otp:ip-hour:127.0.0.1');
    }

    public function test_new_mr_signs_up_with_role_and_consent(): void
    {
        $body = $this->login('98220 41736', ['role' => 'mr', 'consent' => true, 'locale' => 'mr']);

        $this->assertTrue($body['is_new']);
        $this->assertNotEmpty($body['token']);
        $this->assertSame('mr', $body['user']['role']);
        $this->assertSame('mr', $body['user']['locale']);
        $this->assertFalse($body['user']['profile_complete']);
        $user = User::firstWhere('phone', self::PHONE);
        $this->assertNotNull($user->consent_at);
        $this->assertSame('2026-12', $user->privacy_policy_version);

        $this->withToken($body['token'])->getJson('/api/me')
            ->assertOk()->assertJsonPath('phone', self::PHONE);
    }

    public function test_code_is_stored_hashed_not_plain(): void
    {
        $this->postJson('/api/auth/otp/send', ['phone' => self::PHONE])->assertOk();
        $code = $this->sms->lastCodeFor(self::PHONE);
        $row = OtpCode::firstWhere('phone', self::PHONE);
        $this->assertNotSame($code, $row->code_hash);
        $this->assertSame(64, strlen($row->code_hash));
    }

    public function test_send_answers_the_same_for_unknown_and_known_numbers(): void
    {
        $unknown = $this->postJson('/api/auth/otp/send', ['phone' => self::PHONE])->json();
        User::factory()->create(['phone' => '+919822000001']);
        $known = $this->postJson('/api/auth/otp/send', ['phone' => '+919822000001'])->json();
        $this->assertSame($unknown, $known);
    }

    public function test_sign_up_without_role_or_consent_keeps_the_code_usable(): void
    {
        $this->postJson('/api/auth/otp/send', ['phone' => self::PHONE]);
        $code = $this->sms->lastCodeFor(self::PHONE);

        $this->postJson('/api/auth/otp/verify', ['phone' => self::PHONE, 'code' => $code, 'consent' => true])
            ->assertUnprocessable()->assertJsonValidationErrors('role');
        $this->postJson('/api/auth/otp/verify', ['phone' => self::PHONE, 'code' => $code, 'role' => 'mr'])
            ->assertUnprocessable()->assertJsonValidationErrors('consent');

        $this->postJson('/api/auth/otp/verify', ['phone' => self::PHONE, 'code' => $code, 'role' => 'mr', 'consent' => true])
            ->assertOk();
    }

    public function test_existing_user_logs_in_without_role(): void
    {
        User::factory()->role('doctor')->create(['phone' => self::PHONE]);
        $body = $this->login(self::PHONE);
        $this->assertFalse($body['is_new']);
        $this->assertSame('doctor', $body['user']['role']);
    }

    public function test_code_is_single_use(): void
    {
        User::factory()->create(['phone' => self::PHONE]);
        $this->postJson('/api/auth/otp/send', ['phone' => self::PHONE]);
        $code = $this->sms->lastCodeFor(self::PHONE);

        $this->postJson('/api/auth/otp/verify', ['phone' => self::PHONE, 'code' => $code])->assertOk();
        $this->postJson('/api/auth/otp/verify', ['phone' => self::PHONE, 'code' => $code])
            ->assertUnprocessable()->assertJsonValidationErrors('code');
    }

    public function test_code_expires_after_five_minutes(): void
    {
        User::factory()->create(['phone' => self::PHONE]);
        $this->postJson('/api/auth/otp/send', ['phone' => self::PHONE]);
        $code = $this->sms->lastCodeFor(self::PHONE);

        $this->travel(5)->minutes();
        $this->travel(1)->seconds();
        $this->postJson('/api/auth/otp/verify', ['phone' => self::PHONE, 'code' => $code])
            ->assertUnprocessable();
    }

    public function test_five_wrong_tries_kill_the_code(): void
    {
        User::factory()->create(['phone' => self::PHONE]);
        $this->postJson('/api/auth/otp/send', ['phone' => self::PHONE]);
        $code = $this->sms->lastCodeFor(self::PHONE);
        $wrong = $code === '000000' ? '111111' : '000000';

        for ($i = 0; $i < 5; $i++) {
            $this->postJson('/api/auth/otp/verify', ['phone' => self::PHONE, 'code' => $wrong])->assertUnprocessable();
        }
        $this->postJson('/api/auth/otp/verify', ['phone' => self::PHONE, 'code' => $code])->assertUnprocessable();
    }

    public function test_a_new_code_replaces_the_old_one(): void
    {
        User::factory()->create(['phone' => self::PHONE]);
        $this->postJson('/api/auth/otp/send', ['phone' => self::PHONE]);
        $first = $this->sms->lastCodeFor(self::PHONE);
        $this->travel(61)->seconds();
        $this->postJson('/api/auth/otp/send', ['phone' => self::PHONE])->assertOk();
        $second = $this->sms->lastCodeFor(self::PHONE);

        if ($first !== $second) {
            $this->postJson('/api/auth/otp/verify', ['phone' => self::PHONE, 'code' => $first])->assertUnprocessable();
        }
        $this->postJson('/api/auth/otp/verify', ['phone' => self::PHONE, 'code' => $second])->assertOk();
    }

    public function test_send_is_limited_to_one_per_minute_per_phone(): void
    {
        $this->postJson('/api/auth/otp/send', ['phone' => self::PHONE])->assertOk();
        $this->postJson('/api/auth/otp/send', ['phone' => self::PHONE])
            ->assertStatus(429)->assertHeader('Retry-After');
        $this->assertCount(1, $this->sms->sent);
    }

    public function test_send_is_limited_to_five_per_hour_per_phone(): void
    {
        for ($i = 0; $i < 5; $i++) {
            $this->postJson('/api/auth/otp/send', ['phone' => self::PHONE])->assertOk();
            $this->travel(61)->seconds();
        }
        $this->postJson('/api/auth/otp/send', ['phone' => self::PHONE])->assertStatus(429);
    }

    public function test_send_is_limited_to_twenty_per_hour_per_ip(): void
    {
        for ($i = 0; $i < 20; $i++) {
            $this->postJson('/api/auth/otp/send', ['phone' => sprintf('98220%05d', $i)])->assertOk();
        }
        $this->postJson('/api/auth/otp/send', ['phone' => '9822099999'])->assertStatus(429);
        for ($i = 0; $i <= 20; $i++) {
            RateLimiter::clear('otp:phone-minute:'.sprintf('+9198220%05d', $i));
        }
    }

    public function test_rejects_invalid_numbers(): void
    {
        $this->postJson('/api/auth/otp/send', ['phone' => '12345'])
            ->assertUnprocessable()->assertJsonValidationErrors('phone');
    }

    public function test_blocked_user_cannot_log_in_or_use_old_tokens(): void
    {
        $user = User::factory()->create(['phone' => self::PHONE]);
        $token = $user->createToken('app')->plainTextToken;
        $user->update(['status' => 'blocked']);

        $this->withToken($token)->getJson('/api/me')->assertForbidden();

        $this->postJson('/api/auth/otp/send', ['phone' => self::PHONE]);
        $code = $this->sms->lastCodeFor(self::PHONE);
        $this->app['auth']->forgetGuards();
        $this->postJson('/api/auth/otp/verify', ['phone' => self::PHONE, 'code' => $code])->assertForbidden();
    }

    public function test_logout_revokes_the_token(): void
    {
        User::factory()->create(['phone' => self::PHONE]);
        $token = $this->login(self::PHONE)['token'];
        $this->withToken($token)->postJson('/api/auth/logout')->assertOk();
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson('/api/me')->assertUnauthorized();
    }
}
