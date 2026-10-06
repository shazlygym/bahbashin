<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class LibraryItemResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'title' => $this->title,
            'author' => $this->author,
            'kind' => $this->kind,             // book | memo | other
            'stage' => $this->stage,
            'subject' => $this->subject,
            'availability' => $this->availability, // borrow | sale | both
            'price' => $this->price,
            'phone' => $this->phone,
            'image' => asset_url($this->image),
            'status' => $this->status,         // available | unavailable
            'notes' => $this->notes,
            'is_owner' => (int) ($request->user()?->id ?? 0) === (int) $this->user_id,
        ];
    }
}
