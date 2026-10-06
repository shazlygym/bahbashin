<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\AdResource;
use App\Http\Resources\DeathResource;
use App\Http\Resources\LostItemResource;
use App\Http\Resources\NewsResource;
use App\Models\Ad;
use App\Models\Death;
use App\Models\LostItem;
use App\Models\News;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/** بيانات الشاشة الرئيسية: آخر الأخبار + وفيات + إعلانات */
class HomeController extends Controller
{
    public function __invoke(Request $request): JsonResponse
    {
        return response()->json([
            'news' => NewsResource::collection(
                News::query()->with('author')->ordered()->limit(5)->get()
            ),
            'deaths' => DeathResource::collection(
                Death::query()->latest()->limit(4)->get()
            ),
            'ads' => AdResource::collection(
                Ad::query()->with('user', 'category', 'attachments')->featuredFirst()->limit(6)->get()
            ),
            'lost_items' => LostItemResource::collection(
                LostItem::query()->with('user', 'attachments')->latest()->limit(4)->get()
            ),
        ]);
    }
}
