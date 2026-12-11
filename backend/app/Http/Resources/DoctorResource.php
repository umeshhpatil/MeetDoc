<?php

namespace App\Http\Resources;

use App\Models\Doctor;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin Doctor */
class DoctorResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->user?->name,
            'specialty' => $this->specialty,
            'clinic_name' => $this->clinic_name,
            'address' => $this->address,
            'area' => $this->area,
            'city' => $this->city,
            'lat' => $this->lat,
            'lng' => $this->lng,
            'slot_minutes' => $this->slot_minutes,
            'max_mr_per_day' => $this->max_mr_per_day,
            'accepts_mr' => $this->accepts_mr,
            'is_verified' => (bool) $this->is_verified,
            'directions_url' => $this->directionsUrl(),
        ];
    }
}
