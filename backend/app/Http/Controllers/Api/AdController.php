<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\AdResource;
use App\Models\Ad;
use App\Repositories\AdRepository;
use App\Services\MediaService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

/** الإعلانات العامة من الأهالي */
class AdController extends Controller
{
    private const IMAGE_RULES = [
        'images' => ['sometimes', 'array', 'max:6'],
        'images.*' => ['image', 'mimes:jpg,jpeg,png,webp', 'max:4096'],
    ];

    public function __construct(
        private AdRepository $repo,
        private MediaService $media,
    ) {}

    public function index(Request $request): AnonymousResourceCollection
    {
        return AdResource::collection($this->repo->paginate($request->all()));
    }

    public function show(int $id): AdResource
    {
        return new AdResource($this->repo->findOrFailCached($id));
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'title' => ['required', 'string', 'max:150'],
            'body' => ['required', 'string', 'max:5000'],
            'price' => ['nullable', 'numeric', 'min:0'],
            'phone' => ['nullable', 'string', 'max:20'],
            'place' => ['nullable', 'string', 'max:150'],
            'category_id' => ['nullable', 'exists:categories,id'],
            ...self::IMAGE_RULES,
        ]);

        $ad = $this->repo->create([
            ...collect($data)->except('images')->all(),
            'user_id' => $request->user()->id,
        ]);

        if ($request->hasFile('images')) {
            $ad->addAttachments($this->media->storeImages($request->file('images'), 'ads'));
        }

        $this->repo->flushCache();

        return (new AdResource($ad->load('user', 'category', 'attachments')))
            ->response()
            ->setStatusCode(201);
    }

    public function update(Request $request, Ad $ad): AdResource
    {
        $this->authorize('update', $ad);

        $data = $request->validate([
            'title' => ['sometimes', 'string', 'max:150'],
            'body' => ['sometimes', 'string', 'max:5000'],
            'price' => ['nullable', 'numeric', 'min:0'],
            'phone' => ['nullable', 'string', 'max:20'],
            'place' => ['nullable', 'string', 'max:150'],
            'category_id' => ['nullable', 'exists:categories,id'],
            'remove_attachment_ids' => ['sometimes', 'array'],
            'remove_attachment_ids.*' => ['integer'],
            ...self::IMAGE_RULES,
        ]);

        $this->repo->update($ad, collect($data)->except('images', 'remove_attachment_ids')->all());

        if (! empty($data['remove_attachment_ids'])) {
            $ad->deleteAttachments($data['remove_attachment_ids']);
        }

        if ($request->hasFile('images')) {
            $ad->addAttachments($this->media->storeImages($request->file('images'), 'ads'));
        }

        $this->repo->flushCache();

        return new AdResource($ad->load('user', 'category', 'attachments'));
    }

    public function destroy(Ad $ad): JsonResponse
    {
        $this->authorize('delete', $ad);

        $ad->deleteAllAttachments();
        $ad->delete();
        $this->repo->flushCache();

        return response()->json(['message' => 'تم حذف الإعلان.']);
    }
}
