<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\NotificationResource;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Notifications\DatabaseNotification;

class NotificationController extends Controller
{
    public function index(Request $request): AnonymousResourceCollection
    {
        $paginator = $request->user()->notifications()
            ->paginate(min(50, max(1, (int) ($request->query('per_page', 20)))));

        return NotificationResource::collection($paginator);
    }

    public function markRead(Request $request, string $id): JsonResponse
    {
        $notification = DatabaseNotification::query()
            ->where('notifiable_id', $request->user()->id)
            ->where('id', $id)
            ->firstOrFail();

        $notification->markAsRead();

        return response()->json(['message' => 'تم تعليم الإشعار كمقروء.']);
    }

    public function markAllRead(Request $request): JsonResponse
    {
        $request->user()->unreadNotifications->markAsRead();

        return response()->json(['message' => 'تم تعليم كل الإشعارات كمقروءة.']);
    }
}
