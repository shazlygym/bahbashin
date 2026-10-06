<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Death extends Model
{
    protected $fillable = [
        'user_id', 'deceased_name', 'age', 'death_date', 'funeral_time', 'funeral_mosque',
        'burial_place', 'condolence_place', 'condolence_from', 'condolence_to', 'family_note', 'notes',
    ];

    protected function casts(): array
    {
        return [
            'death_date' => 'date',
            'condolence_from' => 'date',
            'condolence_to' => 'date',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
