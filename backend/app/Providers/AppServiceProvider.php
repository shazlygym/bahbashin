<?php

namespace App\Providers;

use App\Models\Ad;
use App\Models\DeliveryOrder;
use App\Models\Death;
use App\Models\LibraryItem;
use App\Models\LostItem;
use App\Policies\ContentPolicy;
use App\Services\LogSmsSender;
use App\Services\SmsSender;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        // إرسال SMS عبر اللوج (استبدله بـ provider حقيقي عند التشغيل الفعلي)
        $this->app->bind(SmsSender::class, LogSmsSender::class);
    }

    public function boot(): void
    {
        // سياسة المحتوى العامة: المالك يعدل ويحذف، والأدمن يفعل كل شيء
        foreach ([
            Ad::class,
            LostItem::class,
            Death::class,
            LibraryItem::class,
        ] as $model) {
            Gate::policy($model, ContentPolicy::class);
        }
    }
}
