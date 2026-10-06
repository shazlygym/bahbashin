<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class AdResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'title' => $this->title,
            'body' => $this->body,
            'price' => $this->price,
            'phone' => $this->phone,
            'place' => $this->place,
            'is_featured' => $this->is_featured,
            'category' => new CategoryResource($this->whenLoaded('category')),
            'images' => AttachmentResource::collection($this->whenLoaded('attachments')),
            'user' => new UserResource($this->whenLoaded('user')),
            'is_owner' => (int) ($request->user()?->id ?? 0) === (int) $this->user_id,
            'created_at' => $this->created_at?->toISOString(),
        ];
    }
}
