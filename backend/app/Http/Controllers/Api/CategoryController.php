<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\CategoryResource;
use App\Models\Category;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

class CategoryController extends Controller
{
    public function index(Request $request): AnonymousResourceCollection
    {
        $query = Category::query()->where('is_active', true)->orderBy('name');

        if ($type = $request->query('type')) {
            $query->where('type', $type);
        }

        return CategoryResource::collection($query->get());
    }
}
