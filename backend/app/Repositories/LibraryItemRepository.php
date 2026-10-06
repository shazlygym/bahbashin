<?php

namespace App\Repositories;

use App\Models\LibraryItem;
use Illuminate\Database\Eloquent\Builder;

class LibraryItemRepository extends BaseRepository
{
    public function __construct()
    {
        parent::__construct(new LibraryItem);
    }

    public function modelClass(): string
    {
        return LibraryItem::class;
    }

    protected function queryWith(): Builder
    {
        return LibraryItem::query()->with('user');
    }

    protected function applyFilters(Builder $query, array $filters): Builder
    {
        if (! empty($filters['kind'])) {
            $query->where('kind', $filters['kind']);
        }

        if (! empty($filters['stage'])) {
            $query->where('stage', 'like', "%{$filters['stage']}%");
        }

        if (! empty($filters['availability'])) {
            $query->where('availability', $filters['availability']);
        }

        return $query;
    }

    protected function applySearch(Builder $query, string $term): Builder
    {
        return $query->where(function (Builder $q) use ($term) {
            $q->where('title', 'like', "%{$term}%")
                ->orWhere('author', 'like', "%{$term}%")
                ->orWhere('subject', 'like', "%{$term}%");
        });
    }
}
