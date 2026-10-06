<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;

class AdminUserSeeder extends Seeder
{
    public function run(): void
    {
        User::updateOrCreate(
            ['phone' => env('ADMIN_DEFAULT_PHONE', '01000000000')],
            [
                'name' => 'أدمن بهبشين',
                'role' => 'admin',
                'is_blocked' => false,
                'phone_verified_at' => now(),
            ]
        );
    }
}
