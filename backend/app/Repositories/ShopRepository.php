<?php

namespace App\Repositories;

use App\Models\Shop;
use Illuminate\Database\Eloquent\Builder;

class ShopRepository extends BaseRepository
{
    public function __construct()
    {
        parent::__construct(new Shop);
    }

    public function modelClass(): string
    {
        return Shop::class;
    }

    protected function queryWith(): Builder
    {
        return Shop::query()->active()->with('category');
    }

    protected function applyFilters(Builder $query, array $filters): Builder
    {
        if (! empty($filters['category_id'])) {
            $query->where('category_id', (int) $filters['category_id']);
        }

        return $query;
    }

    protected function applySearch(Builder $query, string $term): Builder
    {
        return $query->where(function (Builder $q) use ($term) {
            $q->where('name', 'like', "%{$term}%")
                ->orWhere('owner_name', 'like', "%{$term}%")
                ->orWhere('description', 'like', "%{$term}%");
        });
    }
}
