<?php

namespace Tests\Feature;

use App\Enums\AppointmentStatus;
use App\Models\Appointment;
use App\Models\Doctor;
use App\Models\User;
use Illuminate\Database\UniqueConstraintViolationException;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/** The database itself refuses double bookings (spec section 6). */
class DoubleBookingTest extends TestCase
{
    use RefreshDatabase;

    private function book(Doctor $d, AppointmentStatus $status): Appointment
    {
        return Appointment::create([
            'doctor_id' => $d->id,
            'mr_id' => User::factory()->create()->id,
            'slot_date' => '2026-12-17',
            'slot_start' => '14:20',
            'slot_end' => '14:30',
            'status' => $status,
        ]);
    }

    public function test_released_statuses_do_not_hold_the_slot(): void
    {
        $d = Doctor::factory()->create();
        foreach ([AppointmentStatus::Declined, AppointmentStatus::Cancelled, AppointmentStatus::CounterProposed, AppointmentStatus::Completed, AppointmentStatus::NoShow] as $s) {
            $this->book($d, $s);
        }
        $this->book($d, AppointmentStatus::Pending);
        $this->assertDatabaseCount('appointments', 6);
    }

    public function test_second_pending_or_approved_is_refused(): void
    {
        $d = Doctor::factory()->create();
        $this->book($d, AppointmentStatus::Pending);
        $this->expectException(UniqueConstraintViolationException::class);
        $this->book($d, AppointmentStatus::Approved);
    }

    public function test_cancelling_frees_the_slot(): void
    {
        $d = Doctor::factory()->create();
        $a = $this->book($d, AppointmentStatus::Approved);
        $a->update(['status' => AppointmentStatus::Cancelled]);
        $this->book($d, AppointmentStatus::Pending);
        $this->assertSame(1, Appointment::where('status', 'pending')->count());
    }

    public function test_same_time_with_another_doctor_is_fine(): void
    {
        $this->book(Doctor::factory()->create(), AppointmentStatus::Approved);
        $this->book(Doctor::factory()->create(), AppointmentStatus::Approved);
        $this->assertDatabaseCount('appointments', 2);
    }
}
