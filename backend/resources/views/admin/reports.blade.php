@extends('admin.layout')

@section('title', 'الإبلاغات')

@section('content')
    <div class="topbar">
        <h2>الإبلاغات عن المحتوى</h2>
    </div>

    <div style="display:flex; gap:8px; margin-bottom:18px;">
        @foreach(['pending' => 'معلقة', 'resolved' => 'تم التعامل', 'dismissed' => 'مرفوضة'] as $status => $label)
            <a href="{{ route('admin.reports', ['status' => $status]) }}"
               class="btn btn-sm {{ request('status', 'pending') === $status ? 'btn-primary' : 'btn-outline' }}">{{ $label }}</a>
        @endforeach
    </div>

    <div class="card">
        <table>
            <thead>
            <tr>
                <th>المُبلّغ</th>
                <th>السبب</th>
                <th>المحتوى</th>
                <th>التاريخ</th>
                <th>أكشنز</th>
            </tr>
            </thead>
            <tbody>
            @forelse($reports as $report)
                <tr>
                    <td style="font-weight:700">
                        {{ $report->user?->name ?? '-' }}<br>
                        <small style="color:var(--muted)" dir="ltr">{{ $report->user?->phone }}</small>
                    </td>
                    <td>
                        {{ $report->reason }}
                        @if($report->note)<br><small style="color:var(--muted)">{{ $report->note }}</small>@endif
                    </td>
                    <td>
                        @if($report->reportable)
                            <small>{{ class_basename($report->reportable) }} #{{ $report->reportable_id }}</small><br>
                            @if(isset($report->reportable->title))
                                <b>{{ $report->reportable->title }}</b>
                            @elseif(isset($report->reportable->name))
                                <b>{{ $report->reportable->name }}</b>
                            @elseif(isset($report->reportable->deceased_name))
                                <b>{{ $report->reportable->deceased_name }}</b>
                            @endif
                        @else
                            <small style="color:var(--muted)">المحتوى اتحذف</small>
                        @endif
                    </td>
                    <td><small>{{ $report->created_at->format('Y-m-d') }}</small></td>
                    <td>
                        <div class="actions-cell">
                            <form method="POST" action="{{ route('admin.reports.resolve', $report) }}">
                                @csrf
                                <input type="hidden" name="action" value="resolve">
                                <button class="btn btn-primary btn-sm">تم التعامل</button>
                            </form>
                            <form method="POST" action="{{ route('admin.reports.resolve', $report) }}">
                                @csrf
                                <input type="hidden" name="action" value="dismiss">
                                <button class="btn btn-outline btn-sm">رفض</button>
                            </form>
                            <form method="POST" action="{{ route('admin.reports.delete-content', $report) }}"
                                  onsubmit="return confirm('حذف المحتوى المُبلّغ عنه نهائيًا؟')">
                                @csrf
                                <button class="btn btn-danger btn-sm">حذف المحتوى</button>
                            </form>
                        </div>
                    </td>
                </tr>
            @empty
                <tr><td colspan="5"><div class="empty">لا توجد إبلاغات في هذه الحالة</div></td></tr>
            @endforelse
            </tbody>
        </table>

        <div class="pagination">{{ $reports->links() }}</div>
    </div>
@endsection
