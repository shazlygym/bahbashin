<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Services\MediaService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/** رفع صورة منفردة (مثل صورة البروفايل) وإرجاع رابطها */
class UploadController extends Controller
{
    public function __construct(private MediaService $media) {}

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'image' => ['required', 'image', 'mimes:jpg,jpeg,png,webp', 'max:4096'],
            'folder' => ['nullable', 'string', 'in:misc,library,news,ads,lost-items'],
        ]);

        $path = $this->media->storeImage($request->file('image'), $data['folder'] ?? 'misc');

        return response()->json([
            'path' => $path,
            'url' => asset_url($path),
        ], 201);
    }
}
