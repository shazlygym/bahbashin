<?php

namespace App\Repositories;

use App\Models\DeliveryOrder;
use App\Models\User;
use Illuminate\Database\Eloquent\Builder;

class DeliveryOrderRepository extends BaseRepository
{
    public function __construct()
    {
        parent::__construct(new DeliveryOrder);
    }

    public function modelClass(): string
    {
        return DeliveryOrder::class;
    }

    protected function queryWith(): Builder
    {
        return DeliveryOrder::query()->with('shop', 'user');
    }

    /**
     * الطلبات الخاصة بالمستخدم فقط (والأدمن يرى الجميع من اللوحة).
     */
    public function forUser(User $user, array $filters = [])
    {
        $query = $this->queryWith()->where('user_id', $user->id);

        if (! empty($filters['status'])) {
            $query->where('status', $filters['status']);
        }

        return $query->latest()->paginate(max(1, min(50, (int) ($filters['per_page'] ?? 15))));
    }
}
