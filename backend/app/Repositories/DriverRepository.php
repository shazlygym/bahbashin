<?php

namespace App\Repositories;

use App\Models\Driver;
use Illuminate\Database\Eloquent\Builder;

class DriverRepository extends BaseRepository
{
    public function __construct()
    {
        parent::__construct(new Driver);
    }

    public function modelClass(): string
    {
        return Driver::class;
    }

    protected function queryWith(): Builder
    {
        return Driver::query()->active();
    }

    protected function applyFilters(Builder $query, array $filters): Builder
    {
        if (! empty($filters['vehicle_type'])) {
            $query->where('vehicle_type', 'like', "%{$filters['vehicle_type']}%");
        }

        return $query;
    }

    protected function applySearch(Builder $query, string $term): Builder
    {
        return $query->where(function (Builder $q) use ($term) {
            $q->where('name', 'like', "%{$term}%")
                ->orWhere('areas', 'like', "%{$term}%");
        });
    }
}
