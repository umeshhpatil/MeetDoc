<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class MrProfile extends Model
{
    protected $primaryKey = 'user_id';

    public $incrementing = false;

    protected $fillable = ['user_id', 'company', 'territory', 'employee_code'];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
