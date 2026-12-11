<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\DoctorResource;
use App\Models\Doctor;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

/** Only the doctor can edit the profile; assistants cannot (spec section 3). */
class DoctorProfileController extends Controller
{
    /** GET /api/doctor/profile */
    public function show(Request $request): JsonResponse|DoctorResource
    {
        $doctor = $request->user()->doctor;
        if (! $doctor) {
            return response()->json(['message' => 'Profile not set up yet.'], 404);
        }

        return new DoctorResource($doctor->load('user'));
    }

    /** PUT /api/doctor/profile */
    public function update(Request $request): JsonResponse
    {
        $data = $request->validate([
            'name' => ['required', 'string', 'max:100'],
            'specialty' => ['required', 'string', 'max:100'],
            'clinic_name' => ['required', 'string', 'max:150'],
            'address' => ['required', 'string', 'max:255'],
            'area' => ['required', 'string', 'max:100'],
            'city' => ['nullable', 'string', 'max:100'],
            // India's bounding box, roughly; both or neither.
            'lat' => ['nullable', 'required_with:lng', 'numeric', 'between:6,37'],
            'lng' => ['nullable', 'required_with:lat', 'numeric', 'between:68,98'],
            'slot_minutes' => ['sometimes', 'integer', Rule::in(Doctor::SLOT_LENGTHS)],
            'max_mr_per_day' => ['sometimes', 'integer', 'between:1,50'],
            'accepts_mr' => ['sometimes', 'boolean'],
        ]);
        $user = $request->user();
        $user->update(['name' => $data['name']]);
        $fields = collect($data)->except('name')->all();
        $fields['city'] = $fields['city'] ?? 'Pune';

        // is_verified is never set here; only an admin verifies doctors.
        $doctor = $user->doctor()->updateOrCreate([], $fields);
        $user->setRelation('doctor', $doctor);

        // Same 200 whether this created or updated the profile (PUT).
        return (new DoctorResource($doctor->load('user')))->response()->setStatusCode(200);
    }
}
