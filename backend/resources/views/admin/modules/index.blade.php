@extends('admin.layout')

@section('title', $config['label'])

@section('content')
    <div class="topbar">
        <h2>{{ $config['label'] }} <small style="color:var(--muted); font-size:14px; font-weight:500;">({{ $items->total() }})</small></h2>
        <a href="{{ route('admin.module.create', $moduleKey) }}" class="btn btn-primary">إضافة جديد</a>
    </div>

    <div class="card">
        <div class="search-bar">
            <form method="GET" style="display:flex; gap:10px; width:100%;">
                <input type="text" name="q" value="{{ request('q') }}" placeholder="ابحث...">
                @if($config['status_notify'] ?? false)
                    <select name="status" onchange="this.form.submit()">
                        <option value="">كل الحالات</option>
                        @foreach(config('admin.delivery_statuses') as $value => $label)
                            <option value="{{ $value }}" {{ request('status') === $value ? 'selected' : '' }}>{{ $label }}</option>
                        @endforeach
                    </select>
                @endif
                <button class="btn btn-primary btn-sm">بحث</button>
            </form>
        </div>

        <table>
            <thead>
            <tr>
                @foreach($config['fields'] as $field => $fieldConfig)
                    @if($fieldConfig['list'] ?? false)
                        <th>{{ $fieldConfig['label'] }}</th>
                    @endif
                @endforeach
                <th>أكشنز</th>
            </tr>
            </thead>
            <tbody>
            @forelse($items as $item)
                <tr>
                    @foreach($config['fields'] as $field => $fieldConfig)
                        @if($fieldConfig['list'] ?? false)
                            <td>
                                @php
                                    $type = $fieldConfig['type'] ?? 'text';
                                    $value = $item->{$field} ?? null;
                                @endphp
                                @if($type === 'boolean')
                                    <span class="badge {{ $value ? 'badge-green' : 'badge-gray' }}">{{ $value ? 'نعم' : 'لا' }}</span>
                                @elseif($type === 'select')
                                    <span class="badge badge-gray">{{ $fieldConfig['options'][$value] ?? $value }}</span>
                                @elseif($type === 'select_model' && isset($fieldConfig['relation']))
                                    <span class="badge badge-gray">{{ $item->{$fieldConfig['relation']}?->name ?? '-' }}</span>
                                @elseif(in_array($type, ['date', 'datetime-local']) && $value)
                                    {{ $value->format('Y-m-d') }}
                                @elseif(is_numeric($value) && str_contains($field, 'price'))
                                    {{ number_format((float) $value) }} جنيه
                                @else
                                    {{ Str::limit((string) $value, 60) }}
                                @endif
                            </td>
                        @endif
                    @endforeach
                    <td>
                        <div class="actions-cell">
                            <a href="{{ route('admin.module.edit', [$moduleKey, $item->id]) }}" class="btn btn-outline btn-sm">تعديل</a>
                            <form method="POST" action="{{ route('admin.module.destroy', [$moduleKey, $item->id]) }}"
                                  onsubmit="return confirm('تأكيد الحذف؟')">
                                @csrf
                                @method('DELETE')
                                <button class="btn btn-danger btn-sm">حذف</button>
                            </form>
                        </div>
                    </td>
                </tr>
            @empty
                <tr><td colspan="9"><div class="empty">لا توجد عناصر بعد - ابدأ بإضافة أول عنصر</div></td></tr>
            @endforelse
            </tbody>
        </table>

        <div class="pagination">{{ $items->links() }}</div>
    </div>
@endsection
