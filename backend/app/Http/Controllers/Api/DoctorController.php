<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\DoctorResource;
use App\Repositories\DoctorRepository;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

/** دليل أطباء القرية بالتخصص ومواعيد العيادة (يُدار من لوحة الأدمن) */
class DoctorController extends Controller
{
    public function __construct(private DoctorRepository $repo) {}

    public function index(Request $request): AnonymousResourceCollection
    {
        return DoctorResource::collection($this->repo->paginate($request->all()));
    }

    public function show(int $id): DoctorResource
    {
        return new DoctorResource($this->repo->findOrFail($id));
    }
}
