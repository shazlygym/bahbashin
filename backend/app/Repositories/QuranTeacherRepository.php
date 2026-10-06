<?php

namespace App\Repositories;

use App\Models\QuranTeacher;
use Illuminate\Database\Eloquent\Builder;

class QuranTeacherRepository extends BaseRepository
{
    public function __construct()
    {
        parent::__construct(new QuranTeacher);
    }

    public function modelClass(): string
    {
        return QuranTeacher::class;
    }

    protected function queryWith(): Builder
    {
        return QuranTeacher::query()->active();
    }

    protected function applyFilters(Builder $query, array $filters): Builder
    {
        if (! empty($filters['gender'])) {
            $query->where('gender', $filters['gender']);
        }

        if (! empty($filters['type'])) {
            $query->where('type', $filters['type']);
        }

        return $query;
    }

    protected function applySearch(Builder $query, string $term): Builder
    {
        return $query->where(function (Builder $q) use ($term) {
            $q->where('name', 'like', "%{$term}%")
                ->orWhere('place', 'like', "%{$term}%");
        });
    }
}
