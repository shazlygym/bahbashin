<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\DeliveryOrderResource;
use App\Models\DeliveryOrder;
use App\Models\Shop;
use App\Repositories\DeliveryOrderRepository;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Support\Facades\DB;

/** الدليفري - وصلي لحد البيت: طلبات التوصيل من محلات القرية */
class DeliveryOrderController extends Controller
{
    private const STATUS_LABELS = [
        'pending' => 'قيد المراجعة',
        'accepted' => 'تم قبول الطلب',
        'on_the_way' => 'في الطريق إليك',
        'delivered' => 'تم التوصيل',
        'cancelled' => 'ملغي',
    ];

    public function __construct(private DeliveryOrderRepository $repo) {}

    /** طلباتي أنا */
    public function index(Request $request): AnonymousResourceCollection
    {
        return DeliveryOrderResource::collection($this->repo->forUser($request->user(), $request->all()));
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'shop_id' => ['nullable', 'exists:shops,id'],
            'shop_name' => ['required_without:shop_id', 'nullable', 'string', 'max:150'],
            'items' => ['required', 'string', 'max:3000'],
            'address' => ['required', 'string', 'max:300'],
            'phone' => ['required', 'string', 'max:20'],
            'notes' => ['nullable', 'string', 'max:1000'],
        ]);

        $order = DeliveryOrder::create([
            ...$data,
            'user_id' => $request->user()->id,
            'shop_name' => $data['shop_name'] ?? Shop::find($data['shop_id'] ?? null)?->name,
            'status' => 'pending',
        ]);

        return (new DeliveryOrderResource($order->load('shop')))
            ->response()
            ->setStatusCode(201);
    }

    public function show(Request $request, DeliveryOrder $delivery_order): DeliveryOrderResource
    {
        $this->authorizeOwnerOrAdmin($request, $delivery_order);

        return new DeliveryOrderResource($delivery_order->load('shop'));
    }

    /** إلغاء الطلب (المالك فقط، وما دام لسه ما اتقبلش) */
    public function cancel(Request $request, DeliveryOrder $delivery_order): DeliveryOrderResource
    {
        $this->authorizeOwnerOrAdmin($request, $delivery_order);

        if (! in_array($delivery_order->status, ['pending', 'accepted'])) {
            abort(response()->json([
                'message' => 'لا يمكن إلغاء الطلب في حالته الحالية.',
            ], 422));
        }

        $delivery_order->update(['status' => 'cancelled']);

        return new DeliveryOrderResource($delivery_order->load('shop'));
    }

    /** تحديث حالة الطلب - للأدمن فقط (تُستخدم من لوحة التحكم وتفعل إشعارًا) */
    public static function changeStatus(DeliveryOrder $order, string $status): void
    {
        $order->update(['status' => $status]);

        $order->user->notify(new \App\Notifications\DeliveryOrderStatusChanged(
            $order,
            self::STATUS_LABELS[$status] ?? $status
        ));
    }

    private function authorizeOwnerOrAdmin(Request $request, DeliveryOrder $order): void
    {
        if ((int) $order->user_id !== (int) $request->user()->id && ! $request->user()->isAdmin()) {
            abort(403, 'غير مسموح.');
        }
    }
}
