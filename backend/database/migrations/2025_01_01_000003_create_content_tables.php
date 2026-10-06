<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/*
 * جداول المحتوى الذي ينشره أهل القرية (بعد تسجيل الدخول)
 * أو الأدمن: الإعلانات، الأخبار، المفقودات، الوفيات، طلبات الدليفري.
 */
return new class extends Migration
{
    public function up(): void
    {
        // 4. الإعلانات العامة من الأهالي
        Schema::create('ads', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->foreignId('category_id')->nullable()->constrained()->nullOnDelete();
            $table->string('title');
            $table->text('body');
            $table->decimal('price', 10, 2)->nullable();
            $table->string('phone', 20)->nullable();
            $table->string('place')->nullable();
            $table->boolean('is_featured')->default(false);
            $table->timestamps();
            $table->index('category_id');
            $table->index('created_at');
        });

        // 11. الأخبار ومستجدات القرية
        Schema::create('news', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete(); // كاتب الخبر (أدمن)
            $table->string('title');
            $table->text('body');
            $table->string('image')->nullable(); // صورة الغلاف
            $table->boolean('is_pinned')->default(false);
            $table->unsignedBigInteger('views')->default(0);
            $table->timestamp('published_at')->nullable();
            $table->timestamps();
            $table->index('published_at');
        });

        // 8. المفقودات - أشياء أو حيوانات
        Schema::create('lost_items', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->enum('type', ['lost', 'found'])->default('lost'); // مفقود | معاين
            $table->enum('kind', ['item', 'animal'])->default('item'); // شيء | حيوان
            $table->string('title');
            $table->text('description');
            $table->string('place')->nullable(); // مكان الفقد / العثور
            $table->date('lost_date')->nullable();
            $table->string('phone', 20)->nullable();
            $table->enum('status', ['open', 'closed'])->default('open');
            $table->timestamps();
            $table->index(['type', 'kind']);
        });

        // 9. الوفيات - نعي ومواعيد العزاء
        Schema::create('deaths', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->string('deceased_name');
            $table->unsignedSmallInteger('age')->nullable();
            $table->date('death_date')->nullable();
            $table->string('funeral_time')->nullable(); // وقت صلاة الجنازة
            $table->string('funeral_mosque')->nullable();
            $table->string('burial_place')->nullable();
            $table->string('condolence_place')->nullable(); // مكان العزاء
            $table->date('condolence_from')->nullable();
            $table->date('condolence_to')->nullable();
            $table->text('family_note')->nullable(); // أفراد الأسرة
            $table->text('notes')->nullable();
            $table->timestamps();
            $table->index('death_date');
        });

        // 12. الدليفري - وصلي لحد البيت (طلبات توصيل من محلات القرية)
        Schema::create('delivery_orders', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete(); // صاحب الطلب
            $table->foreignId('shop_id')->nullable()->constrained()->nullOnDelete();
            $table->string('shop_name')->nullable(); // لو المحل مش في الدليل
            $table->text('items'); // تفاصيل الطلب
            $table->string('address');
            $table->string('phone', 20);
            $table->text('notes')->nullable();
            $table->enum('status', ['pending', 'accepted', 'on_the_way', 'delivered', 'cancelled'])->default('pending');
            $table->decimal('total_price', 10, 2)->nullable();
            $table->timestamps();
            $table->index(['user_id', 'status']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('delivery_orders');
        Schema::dropIfExists('deaths');
        Schema::dropIfExists('lost_items');
        Schema::dropIfExists('news');
        Schema::dropIfExists('ads');
    }
};
