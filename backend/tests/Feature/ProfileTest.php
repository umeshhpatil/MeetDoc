<?php

namespace Tests\Feature;

use App\Models\Doctor;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class ProfileTest extends TestCase
{
    use RefreshDatabase;

    public function test_mr_completes_profile(): void
    {
        Sanctum::actingAs($mr = User::factory()->create(['name' => null]));

        $this->putJson('/api/mr/profile', [
            'name' => 'Rahul Mehta', 'company' => 'Acme Pharma', 'territory' => 'Pune West',
        ])->assertOk()
            ->assertJsonPath('profile_complete', true)
            ->assertJsonPath('mr_profile.company', 'Acme Pharma');

        $this->putJson('/api/mr/profile', [
            'name' => 'Rahul Mehta', 'company' => 'Acme Pharma', 'territory' => 'Pune East', 'employee_code' => 'PW-1',
        ])->assertOk()->assertJsonPath('mr_profile.territory', 'Pune East');
        $this->assertDatabaseCount('mr_profiles', 1);
    }

    public function test_doctor_cannot_use_mr_endpoint_and_mr_cannot_use_doctor_endpoints(): void
    {
        Sanctum::actingAs(User::factory()->role('doctor')->create());
        $this->putJson('/api/mr/profile', [])->assertForbidden();

        Sanctum::actingAs(User::factory()->create());
        $this->getJson('/api/doctor/profile')->assertForbidden();
    }

    public function test_doctor_sets_up_profile_and_cannot_verify_themselves(): void
    {
        Sanctum::actingAs($doc = User::factory()->role('doctor')->create());
        $this->getJson('/api/doctor/profile')->assertNotFound();

        $this->putJson('/api/doctor/profile', [
            'name' => 'Dr. Sameer Joshi', 'specialty' => 'Cardiologist', 'clinic_name' => 'Joshi Heart Care',
            'address' => 'Paud Road', 'area' => 'Kothrud', 'lat' => 18.5074, 'lng' => 73.8077,
            'slot_minutes' => 10, 'max_mr_per_day' => 6, 'is_verified' => true,
        ])->assertOk()
            ->assertJsonPath('city', 'Pune')
            ->assertJsonPath('is_verified', false)
            ->assertJsonPath('directions_url', 'https://www.google.com/maps/dir/?api=1&destination=18.5074%2C73.8077');

        $this->getJson('/api/me')->assertJsonPath('doctor.clinic_name', 'Joshi Heart Care')
            ->assertJsonPath('profile_complete', true);
    }

    public function test_doctor_profile_validation(): void
    {
        Sanctum::actingAs(User::factory()->role('doctor')->create());
        $this->putJson('/api/doctor/profile', [
            'name' => 'Dr. X', 'specialty' => 'ENT', 'clinic_name' => 'C', 'address' => 'A', 'area' => 'Kothrud',
            'lat' => 18.5, 'slot_minutes' => 7,
        ])->assertUnprocessable()->assertJsonValidationErrors(['lng', 'slot_minutes']);
    }

    public function test_directions_fall_back_to_address_without_a_pin(): void
    {
        $d = Doctor::factory()->create(['lat' => null, 'lng' => null, 'clinic_name' => 'Sai Clinic', 'address' => 'Karve Road']);
        $this->assertStringContainsString('destination=Sai%20Clinic%2C%20Karve%20Road%2C%20Kothrud%2C%20Pune', $d->directionsUrl());
    }

    public function test_update_me_and_save_device(): void
    {
        Sanctum::actingAs($u = User::factory()->create());
        $this->patchJson('/api/me', ['locale' => 'hi', 'name' => 'Priya'])
            ->assertOk()->assertJsonPath('locale', 'hi')->assertJsonPath('name', 'Priya');
        $this->patchJson('/api/me', ['locale' => 'fr'])->assertUnprocessable();

        $this->postJson('/api/devices', ['fcm_token' => 'tok-1', 'platform' => 'android'])->assertCreated();
        $this->postJson('/api/devices', ['fcm_token' => 'tok-1', 'platform' => 'android'])->assertCreated();
        $this->assertDatabaseCount('devices', 1);

        // Same phone, different user: the token moves.
        Sanctum::actingAs(User::factory()->create());
        $this->postJson('/api/devices', ['fcm_token' => 'tok-1', 'platform' => 'android'])->assertCreated();
        $this->assertDatabaseCount('devices', 1);
        $this->assertDatabaseMissing('devices', ['user_id' => $u->id]);
    }
}
