<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\UserResource;
use App\Models\User;
use App\Services\Otp\OtpService;
use App\Support\Phone;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;

class AuthController extends Controller
{
    public function __construct(private readonly OtpService $otp) {}

    /** POST /api/auth/otp/send */
    public function sendOtp(Request $request): JsonResponse
    {
        $data = $request->validate([
            'phone' => ['required', 'string', 'max:20'],
            'locale' => ['nullable', 'in:'.implode(',', User::LOCALES)],
        ]);
        $phone = $this->phone($data['phone']);

        $wait = $this->otp->send($phone, (string) $request->ip(), $data['locale'] ?? 'en');
        if ($wait !== null) {
            return response()->json([
                'message' => 'Too many codes requested. Try again later.',
                'retry_after' => $wait,
            ], 429)->header('Retry-After', (string) $wait);
        }

        // Same answer whether or not the number is registered (spec section 10).
        return response()->json([
            'message' => 'A code has been sent.',
            'expires_in' => OtpService::TTL_MINUTES * 60,
            'resend_after' => 60,
        ]);
    }

    /** POST /api/auth/otp/verify */
    public function verifyOtp(Request $request): JsonResponse
    {
        $data = $request->validate([
            'phone' => ['required', 'string', 'max:20'],
            'code' => ['required', 'digits:6'],
            // Needed only the first time a number logs in.
            'role' => ['nullable', 'in:mr,doctor'],
            'consent' => ['nullable', 'boolean'],
            'locale' => ['nullable', 'in:'.implode(',', User::LOCALES)],
            'device_name' => ['nullable', 'string', 'max:100'],
        ]);
        $phone = $this->phone($data['phone']);
        $user = User::where('phone', $phone)->first();

        // Check sign-up details before using up the code.
        if (! $user && empty($data['role'])) {
            throw ValidationException::withMessages(['role' => 'Choose MR or doctor to sign up.']);
        }
        if ((! $user || ! $user->consent_at) && ! ($data['consent'] ?? false)) {
            throw ValidationException::withMessages(['consent' => 'Please accept the privacy policy.']);
        }

        if (! $this->otp->verify($phone, $data['code'])) {
            throw ValidationException::withMessages(['code' => 'The code is wrong or has expired.']);
        }

        abort_if($user?->status === 'blocked', 403, 'This account is blocked.');

        $isNew = $user === null;
        $user ??= new User(['phone' => $phone, 'role' => $data['role']]);
        if (! $user->consent_at) {
            $user->consent_at = now();
            $user->privacy_policy_version = config('services.privacy_policy_version');
        }
        if (isset($data['locale'])) {
            $user->locale = $data['locale'];
        }
        if ($user->status === 'invited') {
            $user->status = 'active';
        }
        $user->save();

        $token = $user->createToken($data['device_name'] ?? 'app')->plainTextToken;

        return response()->json([
            'token' => $token,
            'is_new' => $isNew,
            'user' => new UserResource($user->fresh()),
        ]);
    }

    /** POST /api/auth/logout */
    public function logout(Request $request): JsonResponse
    {
        $request->user()->currentAccessToken()?->delete();

        return response()->json(['message' => 'Logged out.']);
    }

    private function phone(string $raw): string
    {
        return Phone::normalize($raw)
            ?? throw ValidationException::withMessages(['phone' => 'Enter a valid 10-digit Indian mobile number.']);
    }
}
