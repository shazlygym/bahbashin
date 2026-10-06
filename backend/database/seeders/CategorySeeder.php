<?php

namespace Database\Seeders;

use App\Models\Category;
use Illuminate\Database\Seeder;

class CategorySeeder extends Seeder
{
    public function run(): void
    {
        $categories = [
            'shop' => ['بقالة', 'خضار وفاكهة', 'ملابس', 'إلكترونيات', 'أدوات منزلية', 'مشغولات وأجهزة', 'أخرى'],
            'ad' => ['بيع', 'شراء', 'إيجار', 'وظائف', 'خدمات', 'أخرى'],
            'library' => ['مذكرات', 'كتب خارجية', 'مراجعات', 'كروت وألعاب تعليمية', 'أخرى'],
            'lost' => ['محافظ ومستندات', 'موبايلات', 'مفاتيح', 'أغنام وماشية', 'قطط وكلاب', 'أخرى'],
        ];

        foreach ($categories as $type => $names) {
            foreach ($names as $name) {
                Category::updateOrCreate(['type' => $type, 'name' => $name]);
            }
        }
    }
}
