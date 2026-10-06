<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\CraftsmanResource;
use App\Http\Resources\RatingResource;
use App\Models\Craftsman;
use App\Models\Rating;
use App\Repositories\CraftsmanRepository;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Validation\Rule;

/** دليل الحرفيين - سباكين وكهربائيين وغيرهم بالتقييم ورقم الهاتف */
class CraftsmanController extends Controller
{
    public function __construct(private CraftsmanRepository $repo) {}

    public function index(Request $request): AnonymousResourceCollection
    {
        return CraftsmanResource::collection($this->repo->paginate($request->all()));
    }

    public function show(Request $request, int $id): CraftsmanResource
    {
        $craftsman = Craftsman::query()
            ->active()
            ->with(['ratings' => fn ($q) => $q->with('user')->latest()->limit(20)])
            ->findOrFail($id);

        return new CraftsmanResource($craftsman);
    }

    /** إضافة أو تحديث تقييم المستخدم للحرفي */
    public function rate(Request $request, int $id): JsonResponse
    {
        $data = $request->validate([
            'stars' => ['required', 'integer', 'min:1', 'max:5'],
            'comment' => ['nullable', 'string', 'max:500'],
        ]);

        $craftsman = Craftsman::query()->active()->findOrFail($id);

        // عبر العلاقة: rateable_type و rateable_id يتحطوا تلقائيًا
        $craftsman->ratings()->updateOrCreate(
            ['user_id' => $request->user()->id],
            ['stars' => $data['stars'], 'comment' => $data['comment'] ?? null]
        );

        $craftsman->recalculateRating();

        $myRating = Rating::where('user_id', $request->user()->id)
            ->where('rateable_type', Craftsman::class)
            ->where('rateable_id', $craftsman->id)
            ->first();

        return response()->json([
            'message' => 'شكرًا لتقييمك.',
            'rating_avg' => (float) $craftsman->rating_avg,
            'ratings_count' => $craftsman->ratings_count,
            'my_rating' => new RatingResource($myRating),
        ]);
    }
}
