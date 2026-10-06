<?php

use Illuminate\Support\Facades\Storage;

if (! function_exists('asset_url')) {
    /** رابط كامل لصورة مخزنة على الـ public disk، و null لو مفيش مسار */
    function asset_url(?string $path): ?string
    {
        if (empty($path)) {
            return null;
        }

        if (str_starts_with($path, 'http://') || str_starts_with($path, 'https://')) {
            return $path;
        }

        return Storage::disk('public')->url($path);
    }
}
