<?php

namespace App\Models;

use Database\Factories\UserFactory;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    /** @use HasFactory<UserFactory> */
    use HasApiTokens, HasFactory, Notifiable;

    public const ROLES = ['mr', 'doctor', 'assistant', 'admin'];

    public const LOCALES = ['en', 'hi', 'mr'];

    /** Mirror the column defaults so new models have them before a reload. */
    protected $attributes = [
        'status' => 'active',
        'locale' => 'en',
    ];

    protected $fillable = [
        'role', 'name', 'phone', 'email', 'status', 'locale',
        'consent_at', 'privacy_policy_version',
    ];

    protected function casts(): array
    {
        return [
            'consent_at' => 'datetime',
        ];
    }

    public function mrProfile(): HasOne
    {
        return $this->hasOne(MrProfile::class);
    }

    /** The doctor record of a user whose role is doctor. */
    public function doctor(): HasOne
    {
        return $this->hasOne(Doctor::class);
    }

    /** Doctors an assistant works for. */
    public function assistedDoctors(): BelongsToMany
    {
        return $this->belongsToMany(Doctor::class, 'doctor_assistants')->withTimestamps();
    }

    public function devices(): HasMany
    {
        return $this->hasMany(Device::class);
    }

    public function appointments(): HasMany
    {
        return $this->hasMany(Appointment::class, 'mr_id');
    }

    public function isRole(string ...$roles): bool
    {
        return in_array($this->role, $roles, true);
    }

    /** True once the user has given the details their role needs. */
    public function hasCompletedProfile(): bool
    {
        return match ($this->role) {
            'mr' => $this->name !== null && $this->mrProfile()->exists(),
            'doctor' => $this->name !== null && $this->doctor()->exists(),
            default => $this->name !== null,
        };
    }
}
