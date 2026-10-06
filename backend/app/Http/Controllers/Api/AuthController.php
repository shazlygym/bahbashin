<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\UserResource;
use App\Models\User;
use App\Notifications\WelcomeNotification;
use App\Services\OtpService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;

class AuthController extends Controller
{
    private const PHONE_RULE = ['required', 'string', 'regex:/^01[0125][0-9]{8}$/'];

    /**
     * خطوة 1: طلب كود تحقق برقم الهاتف.
     */
    public function requestOtp(Request $request): JsonResponse
    {
        $data = $request->validate(['phone' => self::PHONE_RULE]);

        $code = app(OtpService::class)->send($data['phone']);

        $response = ['message' => 'تم إرسال كود التحقق برسالة نصية.'];

        // في وضع التطوير فقط: الكود يرجع في الاستجابة بدل إرسال SMS حقيقي
        if (env('OTP_DEBUG', false)) {
            $response['debug_code'] = $code;
        }

        return response()->json($response);
    }

    /**
     * خطوة 2: التحقق من الكود - يدخل المستخدم القديم أو يسجل الجديد.
     */
    public function verifyOtp(Request $request): JsonResponse
    {
        $data = $request->validate([
            'phone' => self::PHONE_RULE,
            'code' => ['required', 'digits:6'],
            'name' => ['nullable', 'string', 'min:3', 'max:100'],
        ]);

        $user = User::where('phone', $data['phone'])->first();
        $isNew = false;

        if (! $user) {
            // رقم جديد: الاسم مطلوب لإتمام التسجيل.
            // التحقق بدون استهلاك الكود هنا، والاستهلاك يتم بعد إرسال الاسم.
            if (empty($data['name'])) {
                if (! app(OtpService::class)->verify($data['phone'], $data['code'], consume: false)) {
                    throw ValidationException::withMessages([
                        'code' => ['كود التحقق غير صحيح أو منتهي الصلاحية.'],
                    ]);
                }

                throw ValidationException::withMessages([
                    'name' => ['رقم جديد - من فضلك أدخل الاسم لإتمام التسجيل.'],
                ]);
            }

            if (! app(OtpService::class)->verify($data['phone'], $data['code'])) {
                throw ValidationException::withMessages([
                    'code' => ['كود التحقق غير صحيح أو منتهي الصلاحية.'],
                ]);
            }

            $user = User::create([
                'name' => $data['name'],
                'phone' => $data['phone'],
                'phone_verified_at' => now(),
            ]);
            $isNew = true;

            $user->notify(new WelcomeNotification);
        } elseif (! $user->phone_verified_at) {
            $user->forceFill(['phone_verified_at' => now()])->save();
        }

        if ($user->is_blocked) {
            abort(response()->json([
                'message' => 'تم إيقاف هذا الحساب مؤقتًا. تواصل مع إدارة التطبيق.',
            ], 403));
        }

        $token = $user->createToken('mobile')->plainTextToken;

        return response()->json([
            'token' => $token,
            'is_new_user' => $isNew,
            'user' => new UserResource($user),
        ]);
    }

    public function me(Request $request): UserResource
    {
        return new UserResource($request->user());
    }

    public function logout(Request $request): JsonResponse
    {
        $request->user()->currentAccessToken()?->delete();

        return response()->json(['message' => 'تم تسجيل الخروج.']);
    }
}
