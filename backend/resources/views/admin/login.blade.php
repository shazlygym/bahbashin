@extends('admin.layout')

@section('title', 'تسجيل دخول الأدمن')

@section('content')
    <div style="max-width: 460px; margin: 8vh auto;">
        <div class="card">
            <h2 style="color: var(--primary); font-weight: 800; margin-bottom: 6px;">لوحة تحكم بهبشين</h2>
            <p style="color: var(--muted); margin-bottom: 24px; font-size: 14px;">
                {{ $step === 'phone' ? 'ادخل رقم هاتف الأدمن لإرسال كود التحقق.' : 'ادخل كود التحقق المرسل لرقم ' . $phone . '.' }}
            </p>

            @if($step === 'phone')
                <form method="POST" action="{{ route('admin.login.send-code') }}">
                    @csrf
                    <div class="form-group">
                        <label>رقم الهاتف</label>
                        <input type="text" name="phone" value="{{ old('phone') }}" placeholder="01xxxxxxxxx" required autofocus>
                    </div>
                    <button type="submit" class="btn btn-primary" style="width: 100%;">إرسال كود التحقق</button>
                </form>
            @else
                @if(!empty($debugCode))
                    <div class="alert alert-success">وضع التطوير: كود التحقق هو <b>{{ $debugCode }}</b></div>
                @endif
                <form method="POST" action="{{ route('admin.login.verify') }}">
                    @csrf
                    <input type="hidden" name="phone" value="{{ $phone }}">
                    <div class="form-group">
                        <label>كود التحقق (6 أرقام)</label>
                        <input type="text" name="code" maxlength="6" inputmode="numeric" pattern="[0-9]{6}" required autofocus>
                    </div>
                    <button type="submit" class="btn btn-primary" style="width: 100%;">دخول</button>
                </form>
            @endif
        </div>
    </div>
@endsection
