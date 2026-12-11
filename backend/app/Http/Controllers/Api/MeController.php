<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\UserResource;
use App\Models\Device;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class MeController extends Controller
{
    /** GET /api/me */
    public function show(Request $request): UserResource
    {
        return new UserResource($request->user());
    }

    /** PATCH /api/me */
    public function update(Request $request): UserResource
    {
        $data = $request->validate([
            'name' => ['sometimes', 'required', 'string', 'max:100'],
            'email' => ['sometimes', 'nullable', 'email', 'max:255'],
            'locale' => ['sometimes', 'in:'.implode(',', User::LOCALES)],
        ]);
        $request->user()->update($data);

        return new UserResource($request->user()->fresh());
    }

    /** POST /api/devices: save a push token. */
    public function storeDevice(Request $request): JsonResponse
    {
        $data = $request->validate([
            'fcm_token' => ['required', 'string', 'max:512'],
            'platform' => ['required', 'in:android,web'],
        ]);
        // A token belongs to one phone; if someone else logs in on it, move it.
        Device::where('fcm_token', $data['fcm_token'])
            ->where('user_id', '!=', $request->user()->id)->delete();
        $request->user()->devices()->updateOrCreate(
            ['fcm_token' => $data['fcm_token']],
            ['platform' => $data['platform']],
        );

        return response()->json(['message' => 'Saved.'], 201);
    }
}
