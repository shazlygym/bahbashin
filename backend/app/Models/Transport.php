<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;

class Transport extends Model
{
    protected $fillable = [
        'line_name', 'from_place', 'to_place', 'times', 'days', 'price', 'phone', 'notes', 'is_active',
    ];

    protected function casts(): array
    {
        return [
            'is_active' => 'boolean',
            'price' => 'float',
        ];
    }

    public function scopeActive(Builder $query): Builder
    {
        return $query->where('is_active', true);
    }

    public function scopeBetween(Builder $query, string $from, string $to): Builder
    {
        return $query->where(function (Builder $q) use ($from, $to) {
            $q->where('from_place', 'like', "%{$from}%")->where('to_place', 'like', "%{$to}%");
        })->orWhere(function (Builder $q) use ($from, $to) {
            $q->where('from_place', 'like', "%{$to}%")->where('to_place', 'like', "%{$from}%");
        });
    }
}
