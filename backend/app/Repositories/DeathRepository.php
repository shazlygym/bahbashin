<?php

namespace App\Repositories;

use App\Models\Death;
use Illuminate\Database\Eloquent\Builder;

class DeathRepository extends BaseRepository
{
    public function __construct()
    {
        parent::__construct(new Death);
    }

    public function modelClass(): string
    {
        return Death::class;
    }

    protected function queryWith(): Builder
    {
        return Death::query()->with('user');
    }

    protected function applyFilters(Builder $query, array $filters): Builder
    {
        if (! empty($filters['user_id'])) {
            $query->where('user_id', (int) $filters['user_id']);
        }

        return $query;
    }

    protected function applySearch(Builder $query, string $term): Builder
    {
        return $query->where(function (Builder $q) use ($term) {
            $q->where('deceased_name', 'like', "%{$term}%")
                ->orWhere('condolence_place', 'like', "%{$term}%");
        });
    }

    /** الأحدث وفاة أولًا */
    protected function orderBy(Builder $query): Builder
    {
        return $query->orderByDesc('death_date')->orderByDesc('created_at');
    }
}
