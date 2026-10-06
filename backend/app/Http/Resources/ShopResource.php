<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ShopResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'category' => new CategoryResource($this->whenLoaded('category')),
            'owner_name' => $this->owner_name,
            'phone' => $this->phone,
            'address' => $this->address,
            'description' => $this->description,
            'image' => asset_url($this->image),
        ];
    }
}
