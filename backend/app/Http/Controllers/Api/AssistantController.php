<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Doctor;
use App\Models\User;
use App\Services\Sms\SmsSender;
use App\Support\Phone;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

/** Doctors manage their clinic assistants (spec section 6, Assistants). */
class AssistantController extends Controller
{
    /** GET /api/doctor/assistants */
    public function index(Request $request): JsonResponse
    {
        return response()->json($this->list($this->doctor($request)));
    }

    /** POST /api/doctor/assistants */
    public function store(Request $request, SmsSender $sms): JsonResponse
    {
        $doctor = $this->doctor($request);
        $data = $request->validate([
            'name' => ['required', 'string', 'max:100'],
            'phone' => ['required', 'string', 'max:20'],
        ]);
        $phone = Phone::normalize($data['phone'])
            ?? throw ValidationException::withMessages(['phone' => 'Enter a valid 10-digit Indian mobile number.']);

        $assistant = DB::transaction(function () use ($doctor, $data, $phone) {
            $user = User::where('phone', $phone)->lockForUpdate()->first();
            if ($user && $user->role !== 'assistant') {
                throw ValidationException::withMessages([
                    'phone' => 'This number already has a MeetDoc account of another type.',
                ]);
            }
            $user ??= User::create([
                'role' => 'assistant',
                'phone' => $phone,
                'name' => $data['name'],
                'status' => 'invited',
            ]);
            $doctor->assistants()->syncWithoutDetaching([$user->id]);

            return $user;
        });

        $sms->sendAssistantInvite($phone, (string) $request->user()->name, $assistant->locale);

        return response()->json($this->list($doctor), 201);
    }

    /** DELETE /api/doctor/assistants/{user} */
    public function destroy(Request $request, User $user): JsonResponse
    {
        $doctor = $this->doctor($request);
        abort_unless($doctor->assistants()->whereKey($user->id)->exists(), 404);
        $doctor->assistants()->detach($user->id);

        // An assistant with no doctors left can no longer use their logins.
        if (! $user->assistedDoctors()->exists()) {
            $user->tokens()->delete();
        }

        return response()->json($this->list($doctor));
    }

    private function doctor(Request $request): Doctor
    {
        return $request->user()->doctor
            ?? abort(409, 'Set up your doctor profile first.');
    }

    private function list(Doctor $doctor): array
    {
        return $doctor->assistants()->orderBy('doctor_assistants.created_at')->get()
            ->map(fn (User $u) => [
                'id' => $u->id,
                'name' => $u->name,
                'phone' => $u->phone,
                'status' => $u->status,
                'added_at' => $u->pivot->created_at?->toIso8601String(),
            ])->all();
    }
}
