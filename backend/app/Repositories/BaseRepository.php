<?php

namespace App\Repositories;

use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Database\Eloquent\Model;

/**
 * مستودع أساسي عام - كل موديول له مستودع يمتد منه
 * ويضيف فلاتره الخاصة عبر البنية queryWith().
 */
abstract class BaseRepository
{
    public function __construct(protected Model $model) {}

    abstract public function modelClass(): string;

    /** استعلام مخصص للموديول (eager loading / scopes) */
    protected function queryWith(): Builder
    {
        return $this->model->newQuery();
    }

    /** تطبيق فلاتر الموديول على الاستعلام */
    protected function applyFilters(Builder $query, array $filters): Builder
    {
        return $query;
    }

    /** تطبيق بحث نصي */
    protected function applySearch(Builder $query, string $term): Builder
    {
        return $query;
    }

    /** ترتيب القائمة */
    protected function orderBy(Builder $query): Builder
    {
        return $query->latest();
    }

    public function paginate(array $filters = [], int $perPage = 15): LengthAwarePaginator
    {
        $query = $this->queryWith();
        $query = $this->applyFilters($query, $filters);

        if (! empty($filters['q'])) {
            $query = $this->applySearch($query, trim((string) $filters['q']));
        }

        $this->orderBy($query);

        $perPage = max(1, min(50, (int) ($filters['per_page'] ?? $perPage)));

        return $query->paginate($perPage)->withQueryString();
    }

    public function findOrFail(int $id): Model
    {
        return $this->queryWith()->findOrFail($id);
    }

    public function create(array $data): Model
    {
        return $this->model->newQuery()->create($data);
    }

    public function update(Model $model, array $data): Model
    {
        $model->update($data);

        return $model->refresh();
    }

    public function delete(Model $model): void
    {
        $model->delete();
    }

    /** قائمة قصيرة بدون صفحات (للرئيسية والبحث) */
    public function take(int $limit, array $filters = []): Collection
    {
        $query = $this->queryWith();
        $query = $this->applyFilters($query, $filters);

        return $this->orderBy($query)->limit($limit)->get();
    }
}
