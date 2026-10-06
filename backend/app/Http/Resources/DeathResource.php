<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class DeathResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'deceased_name' => $this->deceased_name,
            'age' => $this->age,
            'death_date' => $this->death_date?->format('Y-m-d'),
            'funeral_time' => $this->funeral_time,
            'funeral_mosque' => $this->funeral_mosque,
            'burial_place' => $this->burial_place,
            'condolence_place' => $this->condolence_place,
            'condolence_from' => $this->condolence_from?->format('Y-m-d'),
            'condolence_to' => $this->condolence_to?->format('Y-m-d'),
            'family_note' => $this->family_note,
            'notes' => $this->notes,
            'is_owner' => (int) ($request->user()?->id ?? 0) === (int) $this->user_id,
            'created_at' => $this->created_at?->toISOString(),
        ];
    }
}
