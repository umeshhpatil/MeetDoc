<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class DoctorBlock extends Model
{
    public $timestamps = false;

    protected $fillable = ['doctor_id', 'block_date', 'reason'];

    protected function casts(): array
    {
        return ['block_date' => 'date:Y-m-d'];
    }

    public function doctor(): BelongsTo
    {
        return $this->belongsTo(Doctor::class);
    }
}
