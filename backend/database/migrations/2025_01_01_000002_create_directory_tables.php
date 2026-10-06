<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/*
 * جداول الأدلة (Directories): أدمن يديرها من لوحة التحكم
 * ويقرأها التطبيق. المحتوى يضاف ويعدل من اللوحة.
 */
return new class extends Migration
{
    public function up(): void
    {
        // 1. محفظي القرآن - حفظة ومعلمين القرآن الكريم
        Schema::create('quran_teachers', function (Blueprint $table) {
            $table->id();
            $table->string('name');
            $table->string('phone', 20);
            $table->enum('gender', ['male', 'female'])->default('male');
            $table->enum('type', ['teacher', 'hafiz'])->default('teacher'); // معلم تحفيظ | حافظ
            $table->string('place')->nullable(); // المسجد / المكان
            $table->text('notes')->nullable();
            $table->boolean('is_active')->default(true);
            $table->timestamps();
        });

        // 2. الأطباء - دليل أطباء القرية
        Schema::create('doctors', function (Blueprint $table) {
            $table->id();
            $table->string('name');
            $table->string('specialty');
            $table->string('clinic_name')->nullable();
            $table->string('address')->nullable();
            $table->string('phone', 20);
            $table->text('appointment_note')->nullable(); // مواعيد العيادة
            $table->boolean('is_active')->default(true);
            $table->timestamps();
            $table->index('specialty');
        });

        // 5. الحرفيين - سباكين وكهربائيين وغيرهم، بالتقييم
        Schema::create('craftsmen', function (Blueprint $table) {
            $table->id();
            $table->string('name');
            $table->string('craft'); // سباك | كهربائي | حداد | نجار ...
            $table->string('phone', 20);
            $table->text('description')->nullable();
            $table->string('address')->nullable();
            $table->string('image')->nullable();
            $table->decimal('rating_avg', 3, 2)->default(0);
            $table->unsignedInteger('ratings_count')->default(0);
            $table->boolean('is_active')->default(true);
            $table->timestamps();
            $table->index('craft');
        });

        // 6. السواقين - سائقين وتوصيل بالمنطقة
        Schema::create('drivers', function (Blueprint $table) {
            $table->id();
            $table->string('name');
            $table->string('vehicle_type'); // توك توك | سيارة خاصة | نقل بضائع
            $table->string('phone', 20);
            $table->string('areas')->nullable(); // المناطق التي يخدمها
            $table->text('description')->nullable();
            $table->string('price_note')->nullable();
            $table->boolean('is_active')->default(true);
            $table->timestamps();
            $table->index('vehicle_type');
        });

        // 7. الخدمات والحرف - دليل المحلات وأصحاب الحرف
        Schema::create('shops', function (Blueprint $table) {
            $table->id();
            $table->string('name');
            $table->foreignId('category_id')->nullable()->constrained()->nullOnDelete();
            $table->string('owner_name')->nullable();
            $table->string('phone', 20);
            $table->string('address')->nullable();
            $table->text('description')->nullable();
            $table->string('image')->nullable();
            $table->boolean('is_active')->default(true);
            $table->timestamps();
        });

        // 10. المواصلات - خطوط ومواعيد النقل
        Schema::create('transports', function (Blueprint $table) {
            $table->id();
            $table->string('line_name'); // اسم الخط
            $table->string('from_place');
            $table->string('to_place');
            $table->text('times'); // المواعيد
            $table->string('days')->nullable(); // يومياً | الأحد والخميس
            $table->decimal('price', 8, 2)->nullable();
            $table->string('phone', 20)->nullable();
            $table->text('notes')->nullable();
            $table->boolean('is_active')->default(true);
            $table->timestamps();
            $table->index(['from_place', 'to_place']);
        });

        // 3. المكتبة الخدمية - كتب ومذكرات للطلاب
        Schema::create('library_items', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->nullable()->constrained()->nullOnDelete(); // المالك (من الأهالي)
            $table->string('title');
            $table->string('author')->nullable();
            $table->enum('kind', ['book', 'memo', 'other'])->default('book'); // كتاب | مذكرة | أخرى
            $table->string('stage')->nullable(); // الصف / المرحلة
            $table->string('subject')->nullable();
            $table->enum('availability', ['borrow', 'sale', 'both'])->default('borrow'); // استعارة | بيع
            $table->decimal('price', 8, 2)->nullable();
            $table->string('phone', 20)->nullable();
            $table->string('image')->nullable();
            $table->enum('status', ['available', 'unavailable'])->default('available');
            $table->text('notes')->nullable();
            $table->timestamps();
            $table->index('kind');
            $table->index('stage');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('library_items');
        Schema::dropIfExists('transports');
        Schema::dropIfExists('shops');
        Schema::dropIfExists('drivers');
        Schema::dropIfExists('craftsmen');
        Schema::dropIfExists('doctors');
        Schema::dropIfExists('quran_teachers');
    }
};
