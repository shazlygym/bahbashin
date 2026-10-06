@php
    $type = $fieldConfig['type'] ?? 'text';
    $label = $fieldConfig['label'];
    $current = $item?->{$field} ?? $fieldConfig['default'] ?? null;
    $fullWidth = in_array($type, ['textarea']) || str_contains($label, 'عنوان') && count($config['fields']) < 3;
@endphp

<div class="form-group {{ $fullWidth ? 'full' : '' }}">
    @if($type === 'boolean')
        <div class="checkbox-row">
            <input type="hidden" name="{{ $field }}" value="0">
            <input type="checkbox" name="{{ $field }}" value="1" id="f-{{ $field }}" {{ $current ? 'checked' : '' }}>
            <label for="f-{{ $field }}" style="margin:0;">{{ $label }}</label>
        </div>
    @else
        <label>{{ $label }}</label>
        @if($type === 'textarea')
            <textarea name="{{ $field }}">{{ old($field, $current) }}</textarea>
        @elseif($type === 'select')
            <select name="{{ $field }}">
                @foreach($fieldConfig['options'] as $optionValue => $optionLabel)
                    <option value="{{ $optionValue }}" {{ (string) old($field, $current) === (string) $optionValue ? 'selected' : '' }}>{{ $optionLabel }}</option>
                @endforeach
            </select>
        @elseif($type === 'select_model')
            <select name="{{ $field }}">
                <option value="">- بدون -</option>
                @foreach($resolvedSelects[$field] ?? [] as $option)
                    <option value="{{ $option->id }}" {{ (string) old($field, $current) === (string) $option->id ? 'selected' : '' }}>{{ $option->name }}</option>
                @endforeach
            </select>
        @elseif($type === 'image')
            <input type="file" name="{{ $field }}" accept="image/*">
            @if(!empty($current))
                <img src="{{ asset('storage/' . $current) }}" class="img-preview" alt="">
            @endif
        @elseif($type === 'date')
            <input type="date" name="{{ $field }}" value="{{ old($field, $current?->format('Y-m-d') ?? $current) }}">
        @elseif($type === 'datetime-local')
            <input type="datetime-local" name="{{ $field }}" value="{{ old($field, $current?->format('Y-m-d\TH:i') ?? $current) }}">
        @elseif($type === 'number')
            <input type="number" step="any" name="{{ $field }}" value="{{ old($field, $current) }}">
        @else
            <input type="text" name="{{ $field }}" value="{{ old($field, $current) }}">
        @endif
    @endif
</div>
