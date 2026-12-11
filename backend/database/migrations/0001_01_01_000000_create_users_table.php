<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // Login is by phone OTP only, so there is no password.
        Schema::create('users', function (Blueprint $table) {
            $table->id();
            $table->enum('role', ['mr', 'doctor', 'assistant', 'admin']);
            $table->string('name')->nullable();
            $table->string('phone', 16)->unique(); // E.164, e.g. +919822041736
            $table->string('email')->nullable();
            $table->enum('status', ['active', 'invited', 'blocked'])->default('active');
            $table->enum('locale', ['en', 'hi', 'mr'])->default('en');
            $table->timestamp('consent_at')->nullable();
            $table->string('privacy_policy_version', 20)->nullable();
            $table->timestamps();
        });

        Schema::create('sessions', function (Blueprint $table) {
            $table->string('id')->primary();
            $table->foreignId('user_id')->nullable()->index();
            $table->string('ip_address', 45)->nullable();
            $table->text('user_agent')->nullable();
            $table->longText('payload');
            $table->integer('last_activity')->index();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('sessions');
        Schema::dropIfExists('users');
    }
};
