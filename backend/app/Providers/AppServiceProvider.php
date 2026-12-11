<?php

namespace App\Providers;

use App\Services\Sms\LogSmsSender;
use App\Services\Sms\Msg91SmsSender;
use App\Services\Sms\SmsSender;
use Illuminate\Http\Resources\Json\JsonResource;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        $this->app->bind(SmsSender::class, function () {
            return match (config('services.sms.driver')) {
                'msg91' => new Msg91SmsSender(
                    (string) config('services.msg91.auth_key'),
                    config('services.msg91.otp_template_id'),
                    config('services.msg91.invite_template_id'),
                ),
                default => new LogSmsSender,
            };
        });
    }

    public function boot(): void
    {
        JsonResource::withoutWrapping();
    }
}
