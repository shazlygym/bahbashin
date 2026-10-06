@extends('admin.layout')

@section('title', $config['label'] . ' - ' . ($item ? 'تعديل' : 'إضافة'))

@section('content')
    <div class="topbar">
        <h2>{{ $item ? 'تعديل عنصر في' : 'إضافة عنصر في' }} {{ $config['label'] }}</h2>
        <a href="{{ route('admin.module.index', $moduleKey) }}" class="btn btn-outline">رجوع</a>
    </div>

    <div class="card">
        <form method="POST"
              action="{{ $item ? route('admin.module.update', [$moduleKey, $item->id]) : route('admin.module.store', $moduleKey) }}"
              enctype="multipart/form-data">
            @csrf

            <div class="form-grid">
                @foreach($config['fields'] as $field => $fieldConfig)
                    @include('admin.partials.field', [
                        'field' => $field,
                        'fieldConfig' => $fieldConfig,
                        'item' => $item,
                        'resolvedSelects' => $resolvedSelects,
                    ])
                @endforeach
            </div>

            <div style="margin-top: 24px; display:flex; gap:10px;">
                <button type="submit" class="btn btn-primary">{{ $item ? 'حفظ التعديلات' : 'إضافة' }}</button>
                <a href="{{ route('admin.module.index', $moduleKey) }}" class="btn btn-outline">إلغاء</a>
            </div>
        </form>
    </div>
@endsection
