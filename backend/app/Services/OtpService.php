<?php

namespace App\Services;

use App\Models\OtpCode;
use Illuminate\Support\Facades\Cache;
use Illuminate\Validation\ValidationException;

class OtpService
{
    /** أقصى عدد طلبات كود لكل دقيقة لكل رقم */
    private const MAX_PER_MINUTE = 3;

    private const CODE_TTL_MINUTES = 10;

    /**
     * توليد وإرسال كود OTP لرقم معين.
     * يعيد الكود (لاستخدامه في وضع التطوير فقط).
     */
    public function send(string $phone): string
    {
        $this->throttle($phone);

        // إبطال الأكواد القديمة غير المستخدمة لنفس الرقم
        OtpCode::where('phone', $phone)->whereNull('consumed_at')->update(['consumed_at' => now()]);

        $code = str_pad((string) random_int(0, 999999), 6, '0', STR_PAD_LEFT);

        OtpCode::create([
            'phone' => $phone,
            'code' => $code,
            'expires_at' => now()->addMinutes(self::CODE_TTL_MINUTES),
        ]);

        app(SmsSender::class)->send(
            $phone,
            "كود التحقق الخاص بك في تطبيق بهبشين: {$code}"
        );

        return $code;
    }

    /**
     * التحقق من الكود - consume=false يتحقق بدون استهلاك
     * (يُستخدم في التسجيل الجديد: الكود يُستهلك بعد إدخال الاسم فقط).
     */
    public function verify(string $phone, string $code, bool $consume = true): bool
    {
        $otp = OtpCode::where('phone', $phone)
            ->whereNull('consumed_at')
            ->orderByDesc('id')
            ->first();

        if (! $otp || ! $otp->isValid() || ! hash_equals($otp->code, (string) $code)) {
            return false;
        }

        if ($consume) {
            $otp->update(['consumed_at' => now()]);
        }

        return true;
    }

    private function throttle(string $phone): void
    {
        $key = 'otp:req:'.md5($phone);

        if (! Cache::has($key)) {
            Cache::put($key, 0, now()->addMinute());
        }

        $attempts = (int) Cache::increment($key);

        if ($attempts > self::MAX_PER_MINUTE) {
            throw ValidationException::withMessages([
                'phone' => ['محاولات كثيرة جدًا، برجاء الانتظار دقيقة وإعادة المحاولة.'],
            ]);
        }
    }
}
