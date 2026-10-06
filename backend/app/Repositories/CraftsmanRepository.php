<?php

namespace App\Repositories;

use App\Models\Craftsman;
use Illuminate\Database\Eloquent\Builder;

class CraftsmanRepository extends BaseRepository
{
    public function __construct()
    {
        parent::__construct(new Craftsman);
    }

    public function modelClass(): string
    {
        return Craftsman::class;
    }

    protected function queryWith(): Builder
    {
        return Craftsman::query()->active();
    }

    protected function applyFilters(Builder $query, array $filters): Builder
    {
        if (! empty($filters['craft'])) {
            $query->where('craft', 'like', "%{$filters['craft']}%");
        }

        // sort=rating: الأعلى تقييمًا أولًا
        if (($filters['sort'] ?? '') === 'rating') {
            $query->orderByDesc('rating_avg')->orderByDesc('ratings_count');
        }

        return $query;
    }

    protected function applySearch(Builder $query, string $term): Builder
    {
        return $query->where(function (Builder $q) use ($term) {
            $q->where('name', 'like', "%{$term}%")
                ->orWhere('craft', 'like', "%{$term}%");
        });
    }
}
