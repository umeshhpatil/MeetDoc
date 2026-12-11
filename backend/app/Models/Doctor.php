<?php

namespace App\Models;

use Database\Factories\DoctorFactory;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Doctor extends Model
{
    /** @use HasFactory<DoctorFactory> */
    use HasFactory;

    public const SLOT_LENGTHS = [5, 10, 15];

    protected $fillable = [
        'user_id', 'specialty', 'clinic_name', 'address', 'area', 'city',
        'lat', 'lng', 'slot_minutes', 'max_mr_per_day', 'accepts_mr',
    ];

    protected function casts(): array
    {
        return [
            'lat' => 'float',
            'lng' => 'float',
            'slot_minutes' => 'integer',
            'max_mr_per_day' => 'integer',
            'accepts_mr' => 'boolean',
            'is_verified' => 'boolean',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function assistants(): BelongsToMany
    {
        return $this->belongsToMany(User::class, 'doctor_assistants')->withTimestamps();
    }

    public function hours(): HasMany
    {
        return $this->hasMany(DoctorHour::class);
    }

    public function blocks(): HasMany
    {
        return $this->hasMany(DoctorBlock::class);
    }

    public function appointments(): HasMany
    {
        return $this->hasMany(Appointment::class);
    }

    /** Google Maps directions link (spec section 9a). */
    public function directionsUrl(): string
    {
        $destination = $this->lat !== null && $this->lng !== null
            ? "{$this->lat},{$this->lng}"
            : implode(', ', [$this->clinic_name, $this->address, $this->area, $this->city]);

        return 'https://www.google.com/maps/dir/?api=1&destination='.rawurlencode($destination);
    }
}
