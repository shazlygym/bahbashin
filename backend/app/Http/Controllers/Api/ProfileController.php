<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\AdResource;
use App\Http\Resources\DeathResource;
use App\Http\Resources\DeliveryOrderResource;
use App\Http\Resources\LibraryItemResource;
use App\Http\Resources\LostItemResource;
use App\Http\Resources\UserResource;
use App\Models\User;
use App\Services\MediaService;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

/** البروفايل: تعديل البيانات + منشوراتي */
class ProfileController extends Controller
{
    public function __construct(private MediaService $media) {}

    public function update(Request $request): UserResource
    {
        $data = $request->validate([
            'name' => ['sometimes', 'required', 'string', 'min:3', 'max:100'],
            'avatar' => ['sometimes', 'image', 'mimes:jpg,jpeg,png,webp', 'max:2048'],
        ]);

        $user = $request->user();

        if (isset($data['name'])) {
            $user->name = $data['name'];
        }

        if ($request->hasFile('avatar')) {
            $user->avatar = $this->media->storeImage($request->file('avatar'), 'avatars');
        }

        $user->save();

        return new UserResource($user->fresh());
    }

    /** منشورات المستخدم الحالية في كل الموديولز */
    public function posts(Request $request): AnonymousResourceCollection|array
    {
        $request->validate(['type' => ['required', 'in:ads,lost-items,deaths,library-items,delivery-orders']]);

        /** @var User $user */
        $user = $request->user();

        $paginator = match ($type = $request->query('type')) {
            'ads' => $user->ads()->with('category', 'attachments')->latest()->paginate(15),
            'lost-items' => $user->lostItems()->with('attachments')->latest()->paginate(15),
            'deaths' => $user->deaths()->latest()->paginate(15),
            'library-items' => $user->libraryItems()->latest()->paginate(15),
            'delivery-orders' => $user->deliveryOrders()->with('shop')->latest()->paginate(15),
        };

        $resourceClass = match ($type) {
            'ads' => AdResource::class,
            'lost-items' => LostItemResource::class,
            'deaths' => DeathResource::class,
            'library-items' => LibraryItemResource::class,
            'delivery-orders' => DeliveryOrderResource::class,
        };

        return $resourceClass::collection($paginator);
    }
}
