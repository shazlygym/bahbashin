<?php

namespace App\Repositories;

use App\Models\Transport;
use Illuminate\Database\Eloquent\Builder;

class TransportRepository extends BaseRepository
{
    public function __construct()
    {
        parent::__construct(new Transport);
    }

    public function modelClass(): string
    {
        return Transport::class;
    }

    protected function queryWith(): Builder
    {
        return Transport::query()->active();
    }

    protected function applyFilters(Builder $query, array $filters): Builder
    {
        if (! empty($filters['from']) && ! empty($filters['to'])) {
            $query->between($filters['from'], $filters['to']);
        }

        return $query;
    }

    protected function applySearch(Builder $query, string $term): Builder
    {
        return $query->where(function (Builder $q) use ($term) {
            $q->where('line_name', 'like', "%{$term}%")
                ->orWhere('from_place', 'like', "%{$term}%")
                ->orWhere('to_place', 'like', "%{$term}%");
        });
    }
}
