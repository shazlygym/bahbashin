<?php

namespace App\Services;

use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;

/**
 * خدمة رفع وإدارة الصور - تخزين على disk "public".
 */
class MediaService
{
    /**
     * تخزين صورة مرفوعة وإرجاع مسارها النسبي.
     */
    public function storeImage(UploadedFile $file, string $folder): string
    {
        return $file->store('uploads/'.$folder.'/'.now()->format('Y/m'), 'public');
    }

    /**
     * تخزين مجموعة صور وإرجاع مساراتها.
     *
     * @param  UploadedFile[]  $files
     * @return string[]
     */
    public function storeImages(array $files, string $folder): array
    {
        $paths = [];

        foreach ($files as $file) {
            $paths[] = $this->storeImage($file, $folder);
        }

        return $paths;
    }

    /** حذف ملف من الديسك */
    public function delete(string $disk, string $path): void
    {
        Storage::disk($disk)->delete($path);
    }
}
