<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/*
 * الجداول الأساسية: المستخدمين، أكواد التحقق، التصنيفات،
 * المرفقات (صور)، التقييمات، الإبلاغات، والإشعارات.
 */
return new class extends Migration
{
    public function up(): void
    {
        // المستخدمون - تسجيل الدخول برقم الهاتف
        Schema::create('users', function (Blueprint $table) {
            $table->id();
            $table->string('name');
            $table->string('phone', 20)->unique();
            $table->string('avatar')->nullable();
            $table->enum('role', ['user', 'admin'])->default('user');
            $table->boolean('is_blocked')->default(false);
            $table->timestamp('phone_verified_at')->nullable();
            $table->rememberToken();
            $table->timestamps();
        });

        // أكواد OTP لتفعيل رقم الهاتف
        Schema::create('otp_codes', function (Blueprint $table) {
            $table->id();
            $table->string('phone', 20)->index();
            $table->string('code', 10);
            $table->timestamp('expires_at');
            $table->timestamp('consumed_at')->nullable();
            $table->timestamps();
        });

        // تصنيفات مشتركة (للمحلات والإعلانات والمكتبة والمفقودات)
        Schema::create('categories', function (Blueprint $table) {
            $table->id();
            $table->string('type', 30)->index(); // shop | ad | library | lost
            $table->string('name');
            $table->boolean('is_active')->default(true);
            $table->timestamps();
        });

        // مرفقات (صور) polymorphic - للإعلانات والمفقودات وغيرها
        Schema::create('attachments', function (Blueprint $table) {
            $table->id();
            $table->morphs('attachable');
            $table->string('path');
            $table->string('disk')->default('public');
            $table->timestamp('created_at')->nullable();
        });

        // تقييمات (الحرفيين وغيرهم) polymorphic
        Schema::create('ratings', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->morphs('rateable');
            $table->unsignedTinyInteger('stars'); // 1..5
            $table->text('comment')->nullable();
            $table->timestamps();

            $table->unique(['user_id', 'rateable_type', 'rateable_id']);
        });

        // الإبلاغ عن محتوى غير لائق
        Schema::create('reports', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->nullable()->constrained()->nullOnDelete();
            $table->morphs('reportable');
            $table->string('reason');
            $table->text('note')->nullable();
            $table->enum('status', ['pending', 'resolved', 'dismissed'])->default('pending');
            $table->foreignId('handled_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamps();
        });

        // إشعارات قاعدة البيانات (نمط Laravel)
        Schema::create('notifications', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->string('type');
            $table->morphs('notifiable');
            $table->text('data');
            $table->timestamp('read_at')->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('notifications');
        Schema::dropIfExists('reports');
        Schema::dropIfExists('ratings');
        Schema::dropIfExists('attachments');
        Schema::dropIfExists('categories');
        Schema::dropIfExists('otp_codes');
        Schema::dropIfExists('users');
    }
};
