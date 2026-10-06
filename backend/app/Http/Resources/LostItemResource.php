<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class LostItemResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'type' => $this->type,       // lost | found
            'kind' => $this->kind,       // item | animal
            'title' => $this->title,
            'description' => $this->description,
            'place' => $this->place,
            'lost_date' => $this->lost_date?->format('Y-m-d'),
            'phone' => $this->phone,
            'status' => $this->status,   // open | closed
            'images' => AttachmentResource::collection($this->whenLoaded('attachments')),
            'user' => new UserResource($this->whenLoaded('user')),
            'is_owner' => (int) ($request->user()?->id ?? 0) === (int) $this->user_id,
            'created_at' => $this->created_at?->toISOString(),
        ];
    }
}
