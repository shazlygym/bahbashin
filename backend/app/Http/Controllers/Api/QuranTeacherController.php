<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\QuranTeacherResource;
use App\Repositories\QuranTeacherRepository;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

/** محفظي القرآن - حفظة ومعلمي القرآن الكريم (يُدار من لوحة الأدمن) */
class QuranTeacherController extends Controller
{
    public function __construct(private QuranTeacherRepository $repo) {}

    public function index(Request $request): AnonymousResourceCollection
    {
        return QuranTeacherResource::collection($this->repo->paginate($request->all()));
    }

    public function show(int $id): QuranTeacherResource
    {
        return new QuranTeacherResource($this->repo->findOrFail($id));
    }
}
