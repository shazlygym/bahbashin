<?php

namespace App\Repositories;

use App\Models\Ad;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Facades\Cache;

class AdRepository extends BaseRepository
{
    /** مدة كاش قوائم الإعلانات (ثواني) */
    private const CACHE_TTL = 120;

    private const VERSION_KEY = 'ads:version';

    public function __construct()
    {
        parent::__construct(new Ad);
    }

    public function modelClass(): string
    {
        return Ad::class;
    }

    protected function queryWith(): Builder
    {
        return Ad::query()->with('user', 'category', 'attachments');
    }

    protected function applyFilters(Builder $query, array $filters): Builder
    {
        if (! empty($filters['category_id'])) {
            $query->where('category_id', (int) $filters['category_id']);
        }

        if (! empty($filters['user_id'])) {
            $query->where('user_id', (int) $filters['user_id']);
        }

        return $query;
    }

    protected function applySearch(Builder $query, string $term): Builder
    {
        return $query->where(function (Builder $q) use ($term) {
            $q->where('title', 'like', "%{$term}%")
                ->orWhere('body', 'like', "%{$term}%");
        });
    }

    protected function orderBy(Builder $query): Builder
    {
        return $query->featuredFirst();
    }

    /** قائمة صفحات مع كاش بسيط (نسخة الكاش تتغير عند أي تعديل) */
    public function paginate(array $filters = [], int $perPage = 15): LengthAwarePaginator
    {
        $key = $this->listCacheKey($filters);

        return Cache::remember($key, self::CACHE_TTL, fn () => parent::paginate($filters, $perPage));
    }

    /** تفاصيل إعلان مع كاش */
    public function findOrFailCached(int $id): Ad
    {
        return Cache::remember($this->cacheKey('item', ['id' => $id]), self::CACHE_TTL, function () use ($id) {
            return $this->queryWith()->findOrFail($id);
        });
    }

    /** إبطال كاش الإعلانات بعد أي إضافة/تعديل/حذف */
    public function flushCache(): void
    {
        Cache::increment(self::VERSION_KEY);
    }

    private function listCacheKey(array $filters): string
    {
        return $this->cacheKey('list', $filters);
    }

    private function cacheKey(string $scope, array $filters): string
    {
        $version = Cache::get(self::VERSION_KEY, 1);

        return 'ads:v'.$version.':'.$scope.':'.md5(json_encode($filters));
    }
}
