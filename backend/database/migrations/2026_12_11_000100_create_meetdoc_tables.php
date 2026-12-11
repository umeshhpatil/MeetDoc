<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * The MeetDoc schema from MeetDoc-MVP.md section 7.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('mr_profiles', function (Blueprint $table) {
            $table->foreignId('user_id')->primary()->constrained()->cascadeOnDelete();
            $table->string('company');
            $table->string('territory');
            $table->string('employee_code', 50)->nullable();
            $table->timestamps();
        });

        Schema::create('doctors', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->unique()->constrained()->cascadeOnDelete();
            $table->string('specialty', 100)->index();
            $table->string('clinic_name');
            $table->string('address');
            $table->string('area', 100)->index();
            $table->string('city', 100)->default('Pune');
            $table->decimal('lat', 10, 7)->nullable();
            $table->decimal('lng', 10, 7)->nullable();
            $table->unsignedTinyInteger('slot_minutes')->default(10);
            $table->unsignedTinyInteger('max_mr_per_day')->default(6);
            $table->boolean('accepts_mr')->default(true);
            $table->boolean('is_verified')->default(false);
            $table->timestamps();
        });

        Schema::create('doctor_assistants', function (Blueprint $table) {
            $table->id();
            $table->foreignId('doctor_id')->constrained()->cascadeOnDelete();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->timestamps();
            $table->unique(['doctor_id', 'user_id']);
        });

        Schema::create('doctor_hours', function (Blueprint $table) {
            $table->id();
            $table->foreignId('doctor_id')->constrained()->cascadeOnDelete();
            $table->unsignedTinyInteger('weekday'); // ISO: 1 = Monday ... 7 = Sunday
            $table->time('start_time');
            $table->time('end_time');
            $table->index(['doctor_id', 'weekday']);
        });

        Schema::create('doctor_blocks', function (Blueprint $table) {
            $table->id();
            $table->foreignId('doctor_id')->constrained()->cascadeOnDelete();
            $table->date('block_date');
            $table->string('reason')->nullable();
            $table->unique(['doctor_id', 'block_date']);
        });

        Schema::create('appointments', function (Blueprint $table) {
            $table->id();
            $table->foreignId('doctor_id')->constrained()->cascadeOnDelete();
            $table->foreignId('mr_id')->constrained('users')->cascadeOnDelete();
            $table->date('slot_date');
            $table->time('slot_start');
            $table->time('slot_end');
            $table->enum('status', [
                'pending', 'approved', 'counter_proposed', 'declined',
                'cancelled', 'completed', 'no_show',
            ])->default('pending');
            $table->date('proposed_date')->nullable();
            $table->time('proposed_start')->nullable();
            $table->time('proposed_end')->nullable();
            $table->string('decline_reason')->nullable();
            $table->enum('no_show_party', ['mr', 'doctor'])->nullable();
            $table->foreignId('acted_by_user_id')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamp('reminder_sent_at')->nullable();

            // MySQL has no partial unique index, so only pending and approved
            // rows get a non-NULL value here; NULLs never collide. This makes
            // double booking impossible at the database level (spec section 6).
            $table->unsignedTinyInteger('active_slot')->nullable()
                ->storedAs("IF(status IN ('pending','approved'), 1, NULL)");

            $table->timestamps();

            $table->unique(['doctor_id', 'slot_date', 'slot_start', 'active_slot'], 'appointments_no_double_booking');
            $table->index(['mr_id', 'slot_date']);
            $table->index(['status', 'slot_date']);
        });

        Schema::create('visit_notes', function (Blueprint $table) {
            $table->id();
            $table->foreignId('appointment_id')->constrained()->cascadeOnDelete();
            $table->foreignId('mr_id')->constrained('users')->cascadeOnDelete();
            $table->text('note');
            $table->timestamps();
        });

        Schema::create('devices', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->enum('platform', ['android', 'web']);
            $table->string('fcm_token', 512);
            $table->timestamps();
            $table->unique(['user_id', 'fcm_token'], 'devices_user_token_unique');
        });

        Schema::create('otp_codes', function (Blueprint $table) {
            $table->id();
            $table->string('phone', 16)->index();
            $table->string('code_hash', 64);
            $table->unsignedTinyInteger('attempts')->default(0);
            $table->timestamp('expires_at');
            $table->timestamp('consumed_at')->nullable();
            $table->timestamp('created_at')->nullable();
        });
    }

    public function down(): void
    {
        foreach ([
            'otp_codes', 'devices', 'visit_notes', 'appointments', 'doctor_blocks',
            'doctor_hours', 'doctor_assistants', 'doctors', 'mr_profiles',
        ] as $table) {
            Schema::dropIfExists($table);
        }
    }
};
