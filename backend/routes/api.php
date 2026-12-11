<?php

use App\Http\Controllers\Api\AssistantController;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\DoctorProfileController;
use App\Http\Controllers\Api\MeController;
use App\Http\Controllers\Api\MrProfileController;
use Illuminate\Support\Facades\Route;

// Endpoints from MeetDoc-MVP.md section 8, under /api.

Route::post('/auth/otp/send', [AuthController::class, 'sendOtp']);
Route::post('/auth/otp/verify', [AuthController::class, 'verifyOtp'])
    ->middleware('throttle:30,1'); // per IP, on top of 5 tries per code

Route::middleware(['auth:sanctum', 'active'])->group(function () {
    Route::post('/auth/logout', [AuthController::class, 'logout']);

    Route::get('/me', [MeController::class, 'show']);
    Route::patch('/me', [MeController::class, 'update']);
    Route::post('/devices', [MeController::class, 'storeDevice']);

    Route::put('/mr/profile', [MrProfileController::class, 'update'])->middleware('role:mr');

    Route::middleware('role:doctor')->prefix('doctor')->group(function () {
        Route::get('/profile', [DoctorProfileController::class, 'show']);
        Route::put('/profile', [DoctorProfileController::class, 'update']);
        Route::get('/assistants', [AssistantController::class, 'index']);
        Route::post('/assistants', [AssistantController::class, 'store']);
        Route::delete('/assistants/{user}', [AssistantController::class, 'destroy']);
    });
});
