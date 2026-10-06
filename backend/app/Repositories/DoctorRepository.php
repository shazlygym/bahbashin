<?php

namespace App\Repositories;

use App\Models\Doctor;
use Illuminate\Database\Eloquent\Builder;

class DoctorRepository extends BaseRepository
{
    public function __construct()
    {
        parent::__construct(new Doctor);
    }

    public function modelClass(): string
    {
        return Doctor::class;
    }

    protected function queryWith(): Builder
    {
        return Doctor::query()->active();
    }

    protected function applyFilters(Builder $query, array $filters): Builder
    {
        if (! empty($filters['specialty'])) {
            $query->where('specialty', 'like', "%{$filters['specialty']}%");
        }

        return $query;
    }

    protected function applySearch(Builder $query, string $term): Builder
    {
        return $query->where(function (Builder $q) use ($term) {
            $q->where('name', 'like', "%{$term}%")
                ->orWhere('specialty', 'like', "%{$term}%")
                ->orWhere('clinic_name', 'like', "%{$term}%");
        });
    }

    protected function orderBy(Builder $query): Builder
    {
        return $query->orderBy('name');
    }
}
