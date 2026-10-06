<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class DeliveryOrderResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'shop_id' => $this->shop_id,
            'shop' => new ShopResource($this->whenLoaded('shop')),
            'shop_name' => $this->shop_name,
            'items' => $this->items,
            'address' => $this->address,
            'phone' => $this->phone,
            'notes' => $this->notes,
            'status' => $this->status,     // pending | accepted | on_the_way | delivered | cancelled
            'total_price' => $this->total_price,
            'created_at' => $this->created_at?->toISOString(),
        ];
    }
}
