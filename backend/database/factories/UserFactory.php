<?php

namespace Database\Factories;

use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<User>
 */
class UserFactory extends Factory
{
    public function definition(): array
    {
        return [
            'role' => 'mr',
            'name' => fake()->name(),
            'phone' => '+91'.fake()->unique()->numerify('9#########'),
            'status' => 'active',
            'locale' => 'en',
            'consent_at' => now(),
            'privacy_policy_version' => '2026-12',
        ];
    }

    public function role(string $role): static
    {
        return $this->state(['role' => $role]);
    }
}
