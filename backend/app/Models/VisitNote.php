<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Private to the MR who wrote it (spec section 18). */
class VisitNote extends Model
{
    protected $fillable = ['appointment_id', 'mr_id', 'note'];

    public function appointment(): BelongsTo
    {
        return $this->belongsTo(Appointment::class);
    }
}
