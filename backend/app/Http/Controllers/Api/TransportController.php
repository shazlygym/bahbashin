<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\TransportResource;
use App\Repositories\TransportRepository;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

/** المواصلات - خطوط ومواعيد النقل بين القرية والمدن المجاورة (يُدار من لوحة الأدمن) */
class TransportController extends Controller
{
    public function __construct(private TransportRepository $repo) {}

    public function index(Request $request): AnonymousResourceCollection
    {
        return TransportResource::collection($this->repo->paginate($request->all()));
    }

    public function show(int $id): TransportResource
    {
        return new TransportResource($this->repo->findOrFail($id));
    }
}
