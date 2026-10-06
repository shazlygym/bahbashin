<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\ShopResource;
use App\Repositories\ShopRepository;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

/** الخدمات والحرف - دليل محلات وأصحاب حرف القرية (يُدار من لوحة الأدمن) */
class ShopController extends Controller
{
    public function __construct(private ShopRepository $repo) {}

    public function index(Request $request): AnonymousResourceCollection
    {
        return ShopResource::collection($this->repo->paginate($request->all()));
    }

    public function show(int $id): ShopResource
    {
        return new ShopResource($this->repo->findOrFail($id));
    }
}
