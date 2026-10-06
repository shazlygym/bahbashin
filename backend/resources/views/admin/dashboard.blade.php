@extends('admin.layout')

@section('title', 'الرئيسية')

@section('content')
    <div class="topbar">
        <h2>نظرة عامة</h2>
    </div>

    <div class="stats-grid">
        @foreach($stats as $key => $value)
            <div class="stat-card">
                <div class="num">{{ $value }}</div>
                <div class="lbl">{{ [
                    'users' => 'المستخدمين',
                    'blocked_users' => 'مستخدمين موقوفين',
                    'news' => 'الأخبار',
                    'ads' => 'الإعلانات',
                    'lost_items' => 'المفقودات',
                    'deaths' => 'الوفيات',
                    'doctors' => 'الأطباء',
                    'craftsmen' => 'الحرفيين',
                    'drivers' => 'السواقين',
                    'shops' => 'المحلات',
                    'transports' => 'خطوط المواصلات',
                    'library_items' => 'المكتبة',
                    'categories' => 'التصنيفات',
                    'pending_orders' => 'طلبات دليفري نشطة',
                    'pending_reports' => 'إبلاغات معلقة',
                ][$key] ?? $key }}</div>
            </div>
        @endforeach
    </div>

    <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 20px;" class="dash-cols">
        <div class="card">
            <h3 style="margin-bottom: 14px; color: var(--primary);">أحدث الإبلاغات</h3>
            @if($latestReports->isEmpty())
                <div class="empty">لا توجد إبلاغات معلقة</div>
            @else
                <table>
                    <thead><tr><th>المُبلّغ</th><th>السبب</th><th></th></tr></thead>
                    <tbody>
                    @foreach($latestReports as $report)
                        <tr>
                            <td>{{ $report->user?->name ?? '-' }}</td>
                            <td>{{ $report->reason }}<br><small style="color:var(--muted)">{{ $report->note }}</small></td>
                            <td><a class="btn btn-outline btn-sm" href="{{ route('admin.reports') }}">عرض</a></td>
                        </tr>
                    @endforeach
                    </tbody>
                </table>
            @endif
        </div>

        <div class="card">
            <h3 style="margin-bottom: 14px; color: var(--primary);">طلبات دليفري نشطة</h3>
            @if($latestOrders->isEmpty())
                <div class="empty">لا توجد طلبات نشطة</div>
            @else
                <table>
                    <thead><tr><th>العميل</th><th>الطلب</th><th>الحالة</th></tr></thead>
                    <tbody>
                    @foreach($latestOrders as $order)
                        <tr>
                            <td>{{ $order->user?->name ?? '-' }}</td>
                            <td>{{ Str::limit($order->items, 40) }}</td>
                            <td><span class="badge badge-gold">{{ config('admin.delivery_statuses')[$order->status] ?? $order->status }}</span></td>
                        </tr>
                    @endforeach
                    </tbody>
                </table>
            @endif
        </div>
    </div>

    <style>.dash-cols { grid-template-columns: 1fr !important; }</style>
@endsection
