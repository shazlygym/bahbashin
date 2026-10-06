<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\LibraryItemResource;
use App\Models\LibraryItem;
use App\Repositories\LibraryItemRepository;
use App\Services\MediaService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

/** المكتبة الخدمية - كتب ومذكرات للطلاب (استعارة أو بيع) */
class LibraryItemController extends Controller
{
    public function __construct(
        private LibraryItemRepository $repo,
        private MediaService $media,
    ) {}

    public function index(Request $request): AnonymousResourceCollection
    {
        return LibraryItemResource::collection($this->repo->paginate($request->all()));
    }

    public function show(LibraryItem $library_item): LibraryItemResource
    {
        return new LibraryItemResource($library_item->load('user'));
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'title' => ['required', 'string', 'max:150'],
            'author' => ['nullable', 'string', 'max:150'],
            'kind' => ['required', 'in:book,memo,other'],
            'stage' => ['nullable', 'string', 'max:100'],
            'subject' => ['nullable', 'string', 'max:100'],
            'availability' => ['required', 'in:borrow,sale,both'],
            'price' => ['nullable', 'numeric', 'min:0'],
            'phone' => ['nullable', 'string', 'max:20'],
            'notes' => ['nullable', 'string', 'max:1000'],
            'image' => ['sometimes', 'image', 'mimes:jpg,jpeg,png,webp', 'max:4096'],
        ]);

        $item = $this->repo->create([
            ...collect($data)->except('image')->all(),
            'user_id' => $request->user()->id,
        ]);

        if ($request->hasFile('image')) {
            $item->update(['image' => $this->media->storeImage($request->file('image'), 'library')]);
        }

        return (new LibraryItemResource($item->load('user')))
            ->response()
            ->setStatusCode(201);
    }

    public function update(Request $request, LibraryItem $library_item): LibraryItemResource
    {
        $this->authorize('update', $library_item);

        $data = $request->validate([
            'title' => ['sometimes', 'string', 'max:150'],
            'author' => ['nullable', 'string', 'max:150'],
            'kind' => ['sometimes', 'in:book,memo,other'],
            'stage' => ['nullable', 'string', 'max:100'],
            'subject' => ['nullable', 'string', 'max:100'],
            'availability' => ['sometimes', 'in:borrow,sale,both'],
            'price' => ['nullable', 'numeric', 'min:0'],
            'phone' => ['nullable', 'string', 'max:20'],
            'notes' => ['nullable', 'string', 'max:1000'],
            'status' => ['sometimes', 'in:available,unavailable'],
            'image' => ['sometimes', 'image', 'mimes:jpg,jpeg,png,webp', 'max:4096'],
        ]);

        $this->repo->update($library_item, collect($data)->except('image')->all());

        if ($request->hasFile('image')) {
            $library_item->update(['image' => $this->media->storeImage($request->file('image'), 'library')]);
        }

        return new LibraryItemResource($library_item->load('user'));
    }

    public function destroy(LibraryItem $library_item): JsonResponse
    {
        $this->authorize('delete', $library_item);

        $library_item->delete();

        return response()->json(['message' => 'تم حذف العنصر من المكتبة.']);
    }
}
