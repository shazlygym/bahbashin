<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Craftsman extends Model
{
    protected $fillable = [
        'name', 'craft', 'phone', 'description', 'address', 'image',
        'rating_avg', 'ratings_count', 'is_active',
    ];

    protected function casts(): array
    {
        return [
            'is_active' => 'boolean',
            'rating_avg' => 'float',
        ];
    }

    public function ratings(): \Illuminate\Database\Eloquent\Relations\MorphMany
    {
        return $this->morphMany(Rating::class, 'rateable');
    }

    /** إعادة حساب متوسط التقييم وعدد التقييمات */
    public function recalculateRating(): void
    {
        $agg = $this->ratings()->selectRaw('COUNT(*) as count, AVG(stars) as avg')->first();

        $this->forceFill([
            'ratings_count' => (int) ($agg->count ?? 0),
            'rating_avg' => round((float) ($agg->avg ?? 0), 2),
        ])->saveQuietly();
    }

    public function scopeActive(Builder $query): Builder
    {
        return $query->where('is_active', true);
    }
}
