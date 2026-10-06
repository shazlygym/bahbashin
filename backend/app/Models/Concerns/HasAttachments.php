<?php

namespace App\Models\Concerns;

use App\Models\Attachment;
use Illuminate\Support\Facades\Storage;

/**
 * لمحتوى له صور متعددة (مثل الإعلانات والمفقودات)
 * عبر جدول attachments الـ polymorphic.
 */
trait HasAttachments
{
    public function attachments(): \Illuminate\Database\Eloquent\Relations\MorphMany
    {
        return $this->morphMany(Attachment::class, 'attachable');
    }

    /** إضافة صور جديدة (مسارات تم رفعها مسبقًا) */
    public function addAttachments(array $paths): void
    {
        foreach ($paths as $path) {
            $this->attachments()->create([
                'path' => $path,
                'disk' => 'public',
            ]);
        }
    }

    /** حذف صور محددة بالـ id مع ملفاتها من الديسك */
    public function deleteAttachments(array $ids): void
    {
        if (empty($ids)) {
            return;
        }

        $items = $this->attachments()->whereIn('id', $ids)->get();

        foreach ($items as $item) {
            Storage::disk($item->disk)->delete($item->path);
            $item->delete();
        }
    }

    /** حذف كل الصور المرفقة مع ملفاتها (يُستخدم عند حذف المحتوى نفسه) */
    public function deleteAllAttachments(): void
    {
        $ids = $this->attachments()->pluck('id')->all();

        $this->deleteAttachments($ids);
    }
}
