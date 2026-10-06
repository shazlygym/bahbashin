<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\NewsResource;
use App\Models\News;
use App\Repositories\NewsRepository;
use App\Services\MediaService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

/** الأخبار ومستجدات القرية - النشر للأدمن فقط، والقراءة للجميع */
class NewsController extends Controller
{
    public function __construct(
        private NewsRepository $repo,
        private MediaService $media,
    ) {}

    public function index(Request $request): AnonymousResourceCollection
    {
        return NewsResource::collection($this->repo->paginate($request->all()));
    }

    public function show(News $news): NewsResource
    {
        // عدّ المشاهدات
        News::withoutTimestamps(fn () => $news->increment('views'));

        return new NewsResource($news->load('author'));
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'title' => ['required', 'string', 'max:200'],
            'body' => ['required', 'string', 'max:10000'],
            'is_pinned' => ['sometimes', 'boolean'],
            'published_at' => ['nullable', 'date'],
            'image' => ['sometimes', 'image', 'mimes:jpg,jpeg,png,webp', 'max:4096'],
        ]);

        $news = $this->repo->create([
            'title' => $data['title'],
            'body' => $data['body'],
            'is_pinned' => (bool) ($data['is_pinned'] ?? false),
            'published_at' => $data['published_at'] ?? now(),
            'user_id' => $request->user()->id,
        ]);

        if ($request->hasFile('image')) {
            $news->update(['image' => $this->media->storeImage($request->file('image'), 'news')]);
        }

        $this->repo->flushCache();

        return (new NewsResource($news->load('author')))
            ->response()
            ->setStatusCode(201);
    }

    public function update(Request $request, News $news): NewsResource
    {
        $data = $request->validate([
            'title' => ['sometimes', 'string', 'max:200'],
            'body' => ['sometimes', 'string', 'max:10000'],
            'is_pinned' => ['sometimes', 'boolean'],
            'published_at' => ['nullable', 'date'],
            'image' => ['sometimes', 'image', 'mimes:jpg,jpeg,png,webp', 'max:4096'],
        ]);

        $this->repo->update($news, collect($data)->except('image')->all());

        if ($request->hasFile('image')) {
            $news->update(['image' => $this->media->storeImage($request->file('image'), 'news')]);
        }

        $this->repo->flushCache();

        return new NewsResource($news->load('author'));
    }

    public function destroy(News $news): JsonResponse
    {
        $news->delete();
        $this->repo->flushCache();

        return response()->json(['message' => 'تم حذف الخبر.']);
    }
}
