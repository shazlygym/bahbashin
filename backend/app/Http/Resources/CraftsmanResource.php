<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class CraftsmanResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $user = $request->user();

        return [
            'id' => $this->id,
            'name' => $this->name,
            'craft' => $this->craft,
            'phone' => $this->phone,
            'description' => $this->description,
            'address' => $this->address,
            'image' => asset_url($this->image),
            'rating_avg' => (float) $this->rating_avg,
            'ratings_count' => $this->ratings_count,
            'ratings' => RatingResource::collection($this->whenLoaded('ratings')),
            'my_rating' => $user
                ? new RatingResource($this->ratings->firstWhere('user_id', $user->id) ?? null)
                : null,
        ];
    }
}
