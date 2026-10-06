<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Services\OtpService;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Validation\ValidationException;

/** تسجيل دخول الأدمن للوحة التحكم بنفس نظام OTP */
class AdminAuthController extends Controller
{
    public function showLogin(Request $request)
    {
        if ($request->session()->has('admin_id')) {
            return redirect()->route('admin.dashboard');
        }

        return view('admin.login', ['step' => 'phone']);
    }

    public function sendCode(Request $request)
    {
        $data = $request->validate(['phone' => ['required', 'string']]);

        $user = User::where('phone', $data['phone'])->first();

        if (! $user || ! $user->isAdmin()) {
            return back()->withErrors(['phone' => 'هذا الرقم ليس مسجل كأدمن.'])->withInput();
        }

        $code = app(OtpService::class)->send($user->phone);

        $request->session()->put('admin_otp_phone', $user->phone);

        return view('admin.login', [
            'step' => 'code',
            'phone' => $user->phone,
            'debugCode' => env('OTP_DEBUG', false) ? $code : null,
        ]);
    }

    public function verifyCode(Request $request)
    {
        $data = $request->validate([
            'phone' => ['required', 'string'],
            'code' => ['required', 'digits:6'],
        ]);

        if (! app(OtpService::class)->verify($data['phone'], $data['code'])) {
            throw ValidationException::withMessages(['code' => ['كود التحقق غير صحيح أو منتهي.']]);
        }

        $user = User::where('phone', $data['phone'])->firstOrFail();

        $request->session()->forget('admin_otp_phone');
        $request->session()->put('admin_id', $user->id);
        $request->session()->regenerate();

        return redirect()->route('admin.dashboard');
    }

    public function logout(Request $request)
    {
        $request->session()->forget('admin_id');

        return redirect()->route('admin.login');
    }
}
