<?php

namespace Database\Seeders;

use App\Models\Doctor;
use App\Models\User;
use Illuminate\Database\Seeder;

/**
 * Demo doctors in Kothrud, the same ones as the app's early-access build.
 * Phone numbers use the 90000 0000x range so they are obviously fake.
 */
class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        $doctors = [
            ['Dr. Sameer Joshi', 'Cardiologist', 'Joshi Heart Care', 'Paud Road', 'Kothrud', 18.5074, 73.8077, 10, 6, [2, 4, 6], '14:00', '15:00'],
            ['Dr. Anjali Kulkarni', 'Paediatrician', 'Sai Child Clinic', 'Karve Road', 'Kothrud', 18.5051, 73.8165, 10, 4, [1, 3, 5], '11:30', '12:30'],
            ['Dr. Meera Deshpande', 'General Physician', 'Deshpande Clinic', 'Mayur Colony', 'Kothrud', 18.5110, 73.8050, 15, 4, [1, 2, 3, 4, 5, 6], '16:00', '17:00'],
            ['Dr. Aparna Bhide', 'Cardiologist', 'Lifeline Clinic', 'Karve Nagar', 'Karve Nagar', 18.4900, 73.8190, 10, 6, [1, 3, 5, 6], '17:30', '18:30'],
            ['Dr. Imran Sayyed', 'Physician', 'Sayyed Clinic', 'Kothrud Depot', 'Kothrud', 18.5030, 73.7950, 5, 8, [1, 3, 6], '13:00', '14:00'],
            ['Dr. Kavita Rao', 'Dermatologist', 'Rao Skin Clinic', 'Bhusari Colony', 'Kothrud', 18.5080, 73.7880, 10, 5, [2, 4, 6], '15:00', '16:00'],
            ['Dr. Rohan Patil', 'Orthopaedic', 'Patil Bone & Joint', 'Erandwane', 'Erandwane', 18.5100, 73.8300, 15, 4, [1, 2, 3, 4, 5], '12:00', '13:00'],
            ['Dr. Nikhil Gokhale', 'ENT', 'Gokhale ENT', 'Dahanukar Colony', 'Kothrud', 18.4980, 73.8120, 10, 4, [2, 5], '11:00', '12:00'],
        ];

        foreach ($doctors as $i => [$name, $specialty, $clinic, $address, $area, $lat, $lng, $slot, $max, $days, $from, $to]) {
            $user = User::updateOrCreate(
                ['phone' => sprintf('+9190000000%02d', $i + 1)],
                ['role' => 'doctor', 'name' => $name, 'status' => 'active', 'consent_at' => now(), 'privacy_policy_version' => '2026-12'],
            );
            $doctor = Doctor::updateOrCreate(['user_id' => $user->id], [
                'specialty' => $specialty, 'clinic_name' => $clinic, 'address' => $address,
                'area' => $area, 'city' => 'Pune', 'lat' => $lat, 'lng' => $lng,
                'slot_minutes' => $slot, 'max_mr_per_day' => $max, 'accepts_mr' => true,
            ]);
            $doctor->forceFill(['is_verified' => true])->save();
            $doctor->hours()->delete();
            foreach ($days as $day) {
                $doctor->hours()->create(['weekday' => $day, 'start_time' => $from, 'end_time' => $to]);
            }
        }
    }
}
