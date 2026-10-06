<?php

namespace App\Notifications;

use App\Models\DeliveryOrder;
use App\Models\User;
use Illuminate\Notifications\Notification;

/** إشعار بتغير حالة طلب دليفري */
class DeliveryOrderStatusChanged extends Notification
{
    public function __construct(public DeliveryOrder $order, public string $statusLabel) {}

    public function via(object $notifiable): array
    {
        return ['database'];
    }

    public function toArray(User $notifiable): array
    {
        return [
            'title' => 'تحديث طلب التوصيل',
            'body' => "طلبك رقم #{$this->order->id} بقيت حالته: {$this->statusLabel}",
            'order_id' => $this->order->id,
        ];
    }
}
