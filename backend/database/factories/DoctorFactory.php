<?php

namespace Database\Factories;

use App\Models\Doctor;
use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<Doctor>
 */
class DoctorFactory extends Factory
{
    public function definition(): array
    {
        return [
            'user_id' => User::factory()->role('doctor'),
            'specialty' => 'General Physician',
            'clinic_name' => fake()->lastName().' Clinic',
            'address' => fake()->streetName(),
            'area' => 'Kothrud',
            'city' => 'Pune',
            'lat' => 18.5074,
            'lng' => 73.8077,
            'slot_minutes' => 10,
            'max_mr_per_day' => 6,
            'accepts_mr' => true,
        ];
    }
}
