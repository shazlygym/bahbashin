<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class DoctorResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'specialty' => $this->specialty,
            'clinic_name' => $this->clinic_name,
            'address' => $this->address,
            'phone' => $this->phone,
            'appointment_note' => $this->appointment_note,
        ];
    }
}
