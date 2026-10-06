<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class TransportResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'line_name' => $this->line_name,
            'from_place' => $this->from_place,
            'to_place' => $this->to_place,
            'times' => $this->times,
            'days' => $this->days,
            'price' => $this->price,
            'phone' => $this->phone,
            'notes' => $this->notes,
        ];
    }
}
