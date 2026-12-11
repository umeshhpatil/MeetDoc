<?php

namespace App\Http\Resources;

use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin User */
class UserResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'role' => $this->role,
            'name' => $this->name,
            'phone' => $this->phone,
            'email' => $this->email,
            'status' => $this->status,
            'locale' => $this->locale,
            'consent_at' => $this->consent_at?->toIso8601String(),
            'profile_complete' => $this->hasCompletedProfile(),
            'mr_profile' => $this->when($this->role === 'mr', fn () => $this->mrProfile ? [
                'company' => $this->mrProfile->company,
                'territory' => $this->mrProfile->territory,
                'employee_code' => $this->mrProfile->employee_code,
            ] : null),
            'doctor' => $this->when($this->role === 'doctor', fn () => $this->doctor
                ? new DoctorResource($this->doctor->setRelation('user', $this->resource))
                : null),
            'assists' => $this->when($this->role === 'assistant', fn () => $this->assistedDoctors()
                ->with('user')->get()
                ->map(fn ($d) => ['doctor_id' => $d->id, 'name' => $d->user->name, 'clinic_name' => $d->clinic_name])),
        ];
    }
}
