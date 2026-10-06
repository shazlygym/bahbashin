<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Ad extends Model
{
    use Concerns\HasAttachments;

    protected $fillable = [
        'user_id', 'category_id', 'title', 'body', 'price', 'phone', 'place', 'is_featured',
    ];

    protected function casts(): array
    {
        return [
            'price' => 'float',
            'is_featured' => 'boolean',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function category(): BelongsTo
    {
        return $this->belongsTo(Category::class);
    }

    /** ترتيب: المميز أولًا ثم الأحدث */
    public function scopeFeaturedFirst(Builder $query): Builder
    {
        return $query->orderByDesc('is_featured')->latest();
    }
}
