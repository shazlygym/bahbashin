@extends('admin.layout')

@section('title', 'المستخدمين')

@section('content')
    <div class="topbar">
        <h2>المستخدمين ({{ $users->total() }})</h2>
    </div>

    <div class="card">
        <div class="search-bar">
            <form method="GET" style="display:flex; gap:10px; width:100%;">
                <input type="text" name="q" value="{{ request('q') }}" placeholder="ابحث بالاسم أو رقم الهاتف...">
                <button class="btn btn-primary btn-sm">بحث</button>
            </form>
        </div>

        <table>
            <thead>
            <tr>
                <th>الاسم</th>
                <th>الهاتف</th>
                <th>النوع</th>
                <th>الحالة</th>
                <th>أكشنز</th>
            </tr>
            </thead>
            <tbody>
            @forelse($users as $user)
                <tr>
                    <td style="font-weight:700">{{ $user->name }}</td>
                    <td dir="ltr">{{ $user->phone }}</td>
                    <td>
                        <span class="badge {{ $user->isAdmin() ? 'badge-green' : 'badge-gray' }}">
                            {{ $user->isAdmin() ? 'أدمن' : 'مستخدم' }}
                        </span>
                    </td>
                    <td>
                        <span class="badge {{ $user->is_blocked ? 'badge-red' : 'badge-green' }}">
                            {{ $user->is_blocked ? 'موقوف' : 'نشط' }}
                        </span>
                    </td>
                    <td>
                        <div class="actions-cell">
                            @unless($user->isAdmin())
                                <form method="POST" action="{{ route('admin.users.toggle-block', $user) }}" onsubmit="return confirm('تأكيد تغيير حالة الحساب؟')">
                                    @csrf
                                    <button class="btn btn-sm {{ $user->is_blocked ? 'btn-outline' : 'btn-danger' }}">
                                        {{ $user->is_blocked ? 'تنشيط' : 'إيقاف' }}
                                    </button>
                                </form>
                            @endunless
                            <form method="POST" action="{{ route('admin.users.toggle-admin', $user) }}" onsubmit="return confirm('تأكيد تغيير الصلاحية؟')">
                                @csrf
                                <button class="btn btn-outline btn-sm">{{ $user->isAdmin() ? 'تحويل لمستخدم' : 'ترقية لأدمن' }}</button>
                            </form>
                        </div>
                    </td>
                </tr>
            @empty
                <tr><td colspan="5"><div class="empty">لا توجد نتائج</div></td></tr>
            @endforelse
            </tbody>
        </table>

        <div class="pagination">{{ $users->links() }}</div>
    </div>
@endsection
