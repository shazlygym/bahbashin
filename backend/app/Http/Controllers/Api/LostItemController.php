<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\LostItemResource;
use App\Models\LostItem;
use App\Repositories\LostItemRepository;
use App\Services\MediaService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

/** المفقودات - إعلانات فقد أو عثور على أشياء وحيوانات */
class LostItemController extends Controller
{
    private const IMAGE_RULES = [
        'images' => ['sometimes', 'array', 'max:6'],
        'images.*' => ['image', 'mimes:jpg,jpeg,png,webp', 'max:4096'],
    ];

    public function __construct(
        private LostItemRepository $repo,
        private MediaService $media,
    ) {}

    public function index(Request $request): AnonymousResourceCollection
    {
        return LostItemResource::collection($this->repo->paginate($request->all()));
    }

    public function show(LostItem $lost_item): LostItemResource
    {
        return new LostItemResource($lost_item->load('user', 'attachments'));
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'type' => ['required', 'in:lost,found'],
            'kind' => ['required', 'in:item,animal'],
            'title' => ['required', 'string', 'max:150'],
            'description' => ['required', 'string', 'max:3000'],
            'place' => ['nullable', 'string', 'max:150'],
            'lost_date' => ['nullable', 'date'],
            'phone' => ['nullable', 'string', 'max:20'],
            ...self::IMAGE_RULES,
        ]);

        $lostItem = $this->repo->create([
            ...collect($data)->except('images')->all(),
            'user_id' => $request->user()->id,
        ]);

        if ($request->hasFile('images')) {
            $lostItem->addAttachments($this->media->storeImages($request->file('images'), 'lost-items'));
        }

        return (new LostItemResource($lostItem->load('user', 'attachments')))
            ->response()
            ->setStatusCode(201);
    }

    public function update(Request $request, LostItem $lost_item): LostItemResource
    {
        $this->authorize('update', $lost_item);

        $data = $request->validate([
            'type' => ['sometimes', 'in:lost,found'],
            'kind' => ['sometimes', 'in:item,animal'],
            'title' => ['sometimes', 'string', 'max:150'],
            'description' => ['sometimes', 'string', 'max:3000'],
            'place' => ['nullable', 'string', 'max:150'],
            'lost_date' => ['nullable', 'date'],
            'phone' => ['nullable', 'string', 'max:20'],
            'remove_attachment_ids' => ['sometimes', 'array'],
            'remove_attachment_ids.*' => ['integer'],
            ...self::IMAGE_RULES,
        ]);

        $this->repo->update($lost_item, collect($data)->except('images', 'remove_attachment_ids')->all());

        if (! empty($data['remove_attachment_ids'])) {
            $lost_item->deleteAttachments($data['remove_attachment_ids']);
        }

        if ($request->hasFile('images')) {
            $lost_item->addAttachments($this->media->storeImages($request->file('images'), 'lost-items'));
        }

        return new LostItemResource($lost_item->load('user', 'attachments'));
    }

    /** غلق الإعلان بعد الوصول للشيء */
    public function close(LostItem $lost_item): LostItemResource
    {
        $this->authorize('update', $lost_item);

        $lost_item->update(['status' => 'closed']);

        return new LostItemResource($lost_item->load('user', 'attachments'));
    }

    public function destroy(LostItem $lost_item): JsonResponse
    {
        $this->authorize('delete', $lost_item);

        $lost_item->deleteAllAttachments();
        $lost_item->delete();

        return response()->json(['message' => 'تم حذف إعلان المفقودات.']);
    }
}
