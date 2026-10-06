<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class LibraryItem extends Model
{
    protected $fillable = [
        'user_id', 'title', 'author', 'kind', 'stage', 'subject',
        'availability', 'price', 'phone', 'image', 'status', 'notes',
    ];

    protected function casts(): array
    {
        return [
            'price' => 'float',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function scopeActive(Builder $query): Builder
    {
        return $query->where('status', 'available');
    }
}
