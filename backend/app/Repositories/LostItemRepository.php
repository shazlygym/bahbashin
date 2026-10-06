<?php

namespace App\Repositories;

use App\Models\LostItem;
use Illuminate\Database\Eloquent\Builder;

class LostItemRepository extends BaseRepository
{
    public function __construct()
    {
        parent::__construct(new LostItem);
    }

    public function modelClass(): string
    {
        return LostItem::class;
    }

    protected function queryWith(): Builder
    {
        return LostItem::query()->with('user', 'attachments');
    }

    protected function applyFilters(Builder $query, array $filters): Builder
    {
        if (! empty($filters['type'])) {
            $query->where('type', $filters['type']);
        }

        if (! empty($filters['kind'])) {
            $query->where('kind', $filters['kind']);
        }

        if (! empty($filters['status'])) {
            $query->where('status', $filters['status']);
        }

        return $query;
    }

    protected function applySearch(Builder $query, string $term): Builder
    {
        return $query->where(function (Builder $q) use ($term) {
            $q->where('title', 'like', "%{$term}%")
                ->orWhere('description', 'like', "%{$term}%")
                ->orWhere('place', 'like', "%{$term}%");
        });
    }
}
