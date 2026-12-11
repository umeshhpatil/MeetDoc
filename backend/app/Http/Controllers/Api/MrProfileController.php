<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\UserResource;
use Illuminate\Http\Request;

class MrProfileController extends Controller
{
    /** PUT /api/mr/profile */
    public function update(Request $request): UserResource
    {
        $data = $request->validate([
            'name' => ['required', 'string', 'max:100'],
            'company' => ['required', 'string', 'max:150'],
            'territory' => ['required', 'string', 'max:150'],
            'employee_code' => ['nullable', 'string', 'max:50'],
        ]);
        $user = $request->user();
        $user->update(['name' => $data['name']]);
        $user->mrProfile()->updateOrCreate([], collect($data)->except('name')->all());

        return new UserResource($user->fresh());
    }
}
