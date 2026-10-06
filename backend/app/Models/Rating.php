<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\MorphTo;

class Rating extends Model
{
    protected $fillable = ['user_id', 'stars', 'comment'];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function rateable(): MorphTo
    {
        return $this->morphTo();
    }

    protected static function booted(): void
    {
        // إعادة حساب متوسط تقييم الحرفي بعد أي إضافة أو تعديل أو حذف
        static::saved(fn (Rating $rating) => self::recalculate($rating));
        static::deleted(fn (Rating $rating) => self::recalculate($rating));
    }

    public static function recalculate(Rating $rating): void
    {
        $rateable = $rating->rateable;

        if ($rateable instanceof Craftsman) {
            $rateable->recalculateRating();
        }
    }
}
