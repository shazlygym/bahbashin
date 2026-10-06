<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class DeliveryOrder extends Model
{
    public const STATUSES = ['pending', 'accepted', 'on_the_way', 'delivered', 'cancelled'];

    protected $fillable = [
        'user_id', 'shop_id', 'shop_name', 'items', 'address', 'phone', 'notes', 'status', 'total_price',
    ];

    protected function casts(): array
    {
        return [
            'total_price' => 'float',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function shop(): BelongsTo
    {
        return $this->belongsTo(Shop::class);
    }

    public function scopeForUser(Builder $query, User $user): Builder
    {
        return $user->isAdmin()
            ? $query
            : $query->where('user_id', $user->id);
    }
}
