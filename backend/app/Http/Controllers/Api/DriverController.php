<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\DriverResource;
use App\Repositories\DriverRepository;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

/** دليل السواقين والتوصيل بالمنطقة (يُدار من لوحة الأدمن) */
class DriverController extends Controller
{
    public function __construct(private DriverRepository $repo) {}

    public function index(Request $request): AnonymousResourceCollection
    {
        return DriverResource::collection($this->repo->paginate($request->all()));
    }

    public function show(int $id): DriverResource
    {
        return new DriverResource($this->repo->findOrFail($id));
    }
}
