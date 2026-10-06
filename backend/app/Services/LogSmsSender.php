<?php

namespace App\Services;

use Illuminate\Support\Facades\Log;

/**
 * مرسل SMS للسجلات فقط - للاستخدام في بيئة التطوير.
 * عند التشغيل الفعلي: أنشئ provider حقيقي (مثل فورنا/الموزع الذي تستخدمه)
 * واربطه بدلًا من هذا في AppServiceProvider.
 */
class LogSmsSender implements SmsSender
{
    public function send(string $phone, string $message): void
    {
        Log::info("[SMS -> {$phone}] {$message}");
    }
}
