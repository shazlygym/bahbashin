<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\DeathResource;
use App\Models\Death;
use App\Repositories\DeathRepository;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

/** الوفيات - نعي ومواعيد العزاء */
class DeathController extends Controller
{
    public function __construct(private DeathRepository $repo) {}

    public function index(Request $request): AnonymousResourceCollection
    {
        return DeathResource::collection($this->repo->paginate($request->all()));
    }

    public function show(Death $death): DeathResource
    {
        return new DeathResource($death->load('user'));
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'deceased_name' => ['required', 'string', 'max:150'],
            'age' => ['nullable', 'integer', 'min:0', 'max:150'],
            'death_date' => ['nullable', 'date'],
            'funeral_time' => ['nullable', 'string', 'max:100'],
            'funeral_mosque' => ['nullable', 'string', 'max:150'],
            'burial_place' => ['nullable', 'string', 'max:150'],
            'condolence_place' => ['nullable', 'string', 'max:150'],
            'condolence_from' => ['nullable', 'date'],
            'condolence_to' => ['nullable', 'date', 'after_or_equal:condolence_from'],
            'family_note' => ['nullable', 'string', 'max:1000'],
            'notes' => ['nullable', 'string', 'max:1000'],
        ]);

        $death = $this->repo->create([
            ...$data,
            'user_id' => $request->user()->id,
        ]);

        return (new DeathResource($death->load('user')))
            ->response()
            ->setStatusCode(201);
    }

    public function update(Request $request, Death $death): DeathResource
    {
        $this->authorize('update', $death);

        $data = $request->validate([
            'deceased_name' => ['sometimes', 'string', 'max:150'],
            'age' => ['nullable', 'integer', 'min:0', 'max:150'],
            'death_date' => ['nullable', 'date'],
            'funeral_time' => ['nullable', 'string', 'max:100'],
            'funeral_mosque' => ['nullable', 'string', 'max:150'],
            'burial_place' => ['nullable', 'string', 'max:150'],
            'condolence_place' => ['nullable', 'string', 'max:150'],
            'condolence_from' => ['nullable', 'date'],
            'condolence_to' => ['nullable', 'date', 'after_or_equal:condolence_from'],
            'family_note' => ['nullable', 'string', 'max:1000'],
            'notes' => ['nullable', 'string', 'max:1000'],
        ]);

        $this->repo->update($death, $data);

        return new DeathResource($death->load('user'));
    }

    public function destroy(Death $death): JsonResponse
    {
        $this->authorize('delete', $death);

        $death->delete();

        return response()->json(['message' => 'تم حذف الإعلان.']);
    }
}
