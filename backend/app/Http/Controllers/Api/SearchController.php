<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\AdResource;
use App\Http\Resources\CraftsmanResource;
use App\Http\Resources\DoctorResource;
use App\Http\Resources\DriverResource;
use App\Http\Resources\NewsResource;
use App\Http\Resources\QuranTeacherResource;
use App\Http\Resources\ShopResource;
use App\Http\Resources\TransportResource;
use App\Http\Controllers\Controller as BaseController;
use App\Models\Ad;
use App\Models\Craftsman;
use App\Models\Doctor;
use App\Models\Driver;
use App\Models\News;
use App\Models\QuranTeacher;
use App\Models\Shop;
use App\Models\Transport;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/** البحث الشامل في كل خدمات القرية */
class SearchController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $q = trim((string) $request->query('q', ''));

        if (mb_strlen($q) < 2) {
            return response()->json(['message' => 'اكتب حرفين على الأقل للبحث.']);
        }

        $like = "%{$q}%";
        $limit = 4;

        return response()->json([
            'quran_teachers' => QuranTeacherResource::collection(
                QuranTeacher::active()->where('name', 'like', $like)->limit($limit)->get()
            ),
            'doctors' => DoctorResource::collection(
                Doctor::active()->where(function ($query) use ($like) {
                    $query->where('name', 'like', $like)->orWhere('specialty', 'like', $like);
                })->limit($limit)->get()
            ),
            'craftsmen' => CraftsmanResource::collection(
                Craftsman::active()->where(function ($query) use ($like) {
                    $query->where('name', 'like', $like)->orWhere('craft', 'like', $like);
                })->limit($limit)->get()
            ),
            'drivers' => DriverResource::collection(
                Driver::active()->where(function ($query) use ($like) {
                    $query->where('name', 'like', $like)->orWhere('areas', 'like', $like);
                })->limit($limit)->get()
            ),
            'shops' => ShopResource::collection(
                Shop::active()->with('category')->where('name', 'like', $like)->limit($limit)->get()
            ),
            'transports' => TransportResource::collection(
                Transport::active()->where(function ($query) use ($like) {
                    $query->where('line_name', 'like', $like)
                        ->orWhere('from_place', 'like', $like)
                        ->orWhere('to_place', 'like', $like);
                })->limit($limit)->get()
            ),
            'news' => NewsResource::collection(
                News::query()->with('author')->where('title', 'like', $like)->limit($limit)->get()
            ),
            'ads' => AdResource::collection(
                Ad::query()->with('user', 'category', 'attachments')
                    ->where('title', 'like', $like)->limit($limit)->get()
            ),
        ]);
    }
}
