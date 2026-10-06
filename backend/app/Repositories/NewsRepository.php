<?php

namespace App\Repositories;

use App\Models\News;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Facades\Cache;

class NewsRepository extends BaseRepository
{
    /** مدة كاش قوائم الأخبار (ثواني) - الأخبار من أكثر المحتوى قراءة */
    private const CACHE_TTL = 300;

    private const VERSION_KEY = 'news:version';

    public function __construct()
    {
        parent::__construct(new News);
    }

    public function modelClass(): string
    {
        return News::class;
    }

    protected function queryWith(): Builder
    {
        return News::query()->with('author');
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
            $q->where('title', 'like', "%{$term}%")
                ->orWhere('body', 'like', "%{$term}%");
        });
    }

    protected function orderBy(Builder $query): Builder
    {
        return $query->ordered();
    }

    /** قائمة صفحات مع كاش بسيط (نسخة الكاش تتغير عند أي تعديل) */
    public function paginate(array $filters = [], int $perPage = 15): LengthAwarePaginator
    {
        $key = 'news:v'.Cache::get(self::VERSION_KEY, 1).':list:'.md5(json_encode($filters));

        return Cache::remember($key, self::CACHE_TTL, fn () => parent::paginate($filters, $perPage));
    }

    public function findOrFailCached(int $id): News
    {
        return Cache::remember(
            'news:v'.Cache::get(self::VERSION_KEY, 1).':item:'.$id,
            self::CACHE_TTL,
            fn () => $this->queryWith()->findOrFail($id)
        );
    }

    /** إبطال كاش الأخبار بعد أي إضافة/تعديل/حذف */
    public function flushCache(): void
    {
        Cache::increment(self::VERSION_KEY);
    }
}
