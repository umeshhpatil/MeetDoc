<?php

namespace Tests\Feature;

use App\Models\Doctor;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class AssistantTest extends TestCase
{
    use RefreshDatabase;

    public function test_doctor_invites_assistant_who_then_logs_in(): void
    {
        $doctor = Doctor::factory()->create();
        Sanctum::actingAs($doctor->user);

        $this->postJson('/api/doctor/assistants', ['name' => 'Neha Pawar', 'phone' => '97630 22815'])
            ->assertCreated()
            ->assertJsonPath('0.phone', '+919763022815')
            ->assertJsonPath('0.status', 'invited');
        $this->assertSame('invite', end($this->sms->sent)['type']);

        $this->app['auth']->forgetGuards();
        // First login: no role needed (already an assistant), consent is.
        $this->postJson('/api/auth/otp/send', ['phone' => '9763022815']);
        $code = $this->sms->lastCodeFor('+919763022815');
        $body = $this->postJson('/api/auth/otp/verify', ['phone' => '9763022815', 'code' => $code, 'consent' => true])
            ->assertOk()->json();

        $this->assertFalse($body['is_new']);
        $this->assertSame('assistant', $body['user']['role']);
        $this->assertSame('active', $body['user']['status']);
        $this->assertSame($doctor->id, $body['user']['assists'][0]['doctor_id']);
    }

    public function test_assistant_cannot_edit_doctor_profile_or_manage_assistants(): void
    {
        $doctor = Doctor::factory()->create();
        $assistant = User::factory()->role('assistant')->create();
        $doctor->assistants()->attach($assistant);
        Sanctum::actingAs($assistant);

        $this->putJson('/api/doctor/profile', ['name' => 'X'])->assertForbidden();
        $this->postJson('/api/doctor/assistants', ['name' => 'Y', 'phone' => '9999999999'])->assertForbidden();
    }

    public function test_cannot_invite_a_number_registered_as_mr(): void
    {
        $doctor = Doctor::factory()->create();
        User::factory()->create(['phone' => '+919822041736']);
        Sanctum::actingAs($doctor->user);

        $this->postJson('/api/doctor/assistants', ['name' => 'Z', 'phone' => '9822041736'])
            ->assertUnprocessable()->assertJsonValidationErrors('phone');
    }

    public function test_one_assistant_can_work_for_two_doctors_and_removal_is_per_doctor(): void
    {
        [$a, $b] = Doctor::factory()->count(2)->create();
        foreach ([$a, $b] as $doc) {
            Sanctum::actingAs($doc->user);
            $this->postJson('/api/doctor/assistants', ['name' => 'Neha', 'phone' => '9763022815'])->assertCreated();
        }
        $assistant = User::firstWhere('phone', '+919763022815');
        $assistant->createToken('web');
        $this->assertCount(2, $assistant->assistedDoctors);

        Sanctum::actingAs($a->user);
        $this->deleteJson("/api/doctor/assistants/{$assistant->id}")->assertOk()->assertJsonCount(0);
        $this->assertCount(1, $assistant->fresh()->assistedDoctors);
        $this->assertCount(1, $assistant->tokens()->get(), 'still works for doctor B');

        Sanctum::actingAs($b->user);
        $this->deleteJson("/api/doctor/assistants/{$assistant->id}")->assertOk();
        $this->assertCount(0, $assistant->tokens()->get(), 'no doctors left: logged out');
    }

    public function test_doctor_cannot_remove_someone_elses_assistant(): void
    {
        [$a, $b] = Doctor::factory()->count(2)->create();
        $assistant = User::factory()->role('assistant')->create();
        $b->assistants()->attach($assistant);
        Sanctum::actingAs($a->user);
        $this->deleteJson("/api/doctor/assistants/{$assistant->id}")->assertNotFound();
    }

    public function test_doctor_must_set_up_profile_before_adding_assistants(): void
    {
        Sanctum::actingAs(User::factory()->role('doctor')->create());
        $this->postJson('/api/doctor/assistants', ['name' => 'N', 'phone' => '9763022815'])->assertStatus(409);
    }
}
