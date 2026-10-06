<?php

use App\Http\Controllers\Api\AdController;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\CategoryController;
use App\Http\Controllers\Api\CraftsmanController;
use App\Http\Controllers\Api\DeathController;
use App\Http\Controllers\Api\DeliveryOrderController;
use App\Http\Controllers\Api\DoctorController;
use App\Http\Controllers\Api\DriverController;
use App\Http\Controllers\Api\HomeController;
use App\Http\Controllers\Api\LibraryItemController;
use App\Http\Controllers\Api\LostItemController;
use App\Http\Controllers\Api\NewsController;
use App\Http\Controllers\Api\NotificationController;
use App\Http\Controllers\Api\ProfileController;
use App\Http\Controllers\Api\QuranTeacherController;
use App\Http\Controllers\Api\ReportController;
use App\Http\Controllers\Api\SearchController;
use App\Http\Controllers\Api\ShopController;
use App\Http\Controllers\Api\TransportController;
use App\Http\Controllers\Api\UploadController;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| واجهة التطبيق API (Sanctum)
|--------------------------------------------------------------------------
*/

/* ============================ المصادقة ============================ */
Route::prefix('auth')->group(function () {
    Route::post('otp/request', [AuthController::class, 'requestOtp']);
    Route::post('otp/verify', [AuthController::class, 'verifyOtp']);

    Route::middleware(['auth:sanctum', 'not.blocked'])->group(function () {
        Route::get('me', [AuthController::class, 'me']);
        Route::post('logout', [AuthController::class, 'logout']);
        Route::post('profile', [ProfileController::class, 'update']);
        Route::get('me/posts', [ProfileController::class, 'posts']);
    });
});

/* ============================ عام ============================ */
Route::get('home', HomeController::class);
Route::get('search', [SearchController::class, 'index']);
Route::get('categories', [CategoryController::class, 'index']);

/* ============ أدلة عامة (قراءة فقط من التطبيق) ============ */
Route::get('quran-teachers', [QuranTeacherController::class, 'index']);
Route::get('quran-teachers/{quran_teacher}', [QuranTeacherController::class, 'show']);

Route::get('doctors', [DoctorController::class, 'index']);
Route::get('doctors/{doctor}', [DoctorController::class, 'show']);

Route::get('craftsmen', [CraftsmanController::class, 'index']);
Route::get('craftsmen/{craftsman}', [CraftsmanController::class, 'show']);

Route::get('drivers', [DriverController::class, 'index']);
Route::get('drivers/{driver}', [DriverController::class, 'show']);

Route::get('shops', [ShopController::class, 'index']);
Route::get('shops/{shop}', [ShopController::class, 'show']);

Route::get('transports', [TransportController::class, 'index']);
Route::get('transports/{transport}', [TransportController::class, 'show']);

Route::get('news', [NewsController::class, 'index']);
Route::get('news/{news}', [NewsController::class, 'show'])->whereNumber('news');

/* ============ محتوى الأهالي (قراءة عامة + إضافة للمسجلين) ============ */
Route::get('ads', [AdController::class, 'index']);
Route::get('ads/{ad}', [AdController::class, 'show']);

Route::get('lost-items', [LostItemController::class, 'index']);
Route::get('lost-items/{lost_item}', [LostItemController::class, 'show']);

Route::get('deaths', [DeathController::class, 'index']);
Route::get('deaths/{death}', [DeathController::class, 'show']);

Route::get('library-items', [LibraryItemController::class, 'index']);
Route::get('library-items/{library_item}', [LibraryItemController::class, 'show']);

/* ============ مسارات تحتاج تسجيل دخول ============ */
Route::middleware(['auth:sanctum', 'not.blocked'])->group(function () {

    // الإعلانات
    Route::post('ads', [AdController::class, 'store']);
    Route::post('ads/{ad}', [AdController::class, 'update']);
    Route::delete('ads/{ad}', [AdController::class, 'destroy']);

    // المفقودات
    Route::post('lost-items', [LostItemController::class, 'store']);
    Route::post('lost-items/{lost_item}', [LostItemController::class, 'update']);
    Route::delete('lost-items/{lost_item}', [LostItemController::class, 'destroy']);
    Route::post('lost-items/{lost_item}/close', [LostItemController::class, 'close']);

    // الوفيات
    Route::post('deaths', [DeathController::class, 'store']);
    Route::post('deaths/{death}', [DeathController::class, 'update']);
    Route::delete('deaths/{death}', [DeathController::class, 'destroy']);

    // المكتبة
    Route::post('library-items', [LibraryItemController::class, 'store']);
    Route::post('library-items/{library_item}', [LibraryItemController::class, 'update']);
    Route::delete('library-items/{library_item}', [LibraryItemController::class, 'destroy']);

    // الأخبار (للأدمن فقط)
    Route::middleware('admin.api')->group(function () {
        Route::post('news', [NewsController::class, 'store']);
        Route::post('news/{news}', [NewsController::class, 'update']);
        Route::delete('news/{news}', [NewsController::class, 'destroy']);
    });

    // تقييم الحرفيين
    Route::post('craftsmen/{craftsman}/ratings', [CraftsmanController::class, 'rate']);

    // الدليفري - وصلي لحد البيت
    Route::get('delivery-orders', [DeliveryOrderController::class, 'index']);
    Route::post('delivery-orders', [DeliveryOrderController::class, 'store']);
    Route::get('delivery-orders/{delivery_order}', [DeliveryOrderController::class, 'show']);
    Route::post('delivery-orders/{delivery_order}/cancel', [DeliveryOrderController::class, 'cancel']);

    // الإبلاغ عن محتوى
    Route::post('reports', [ReportController::class, 'store']);

    // الإشعارات
    Route::get('notifications', [NotificationController::class, 'index']);
    Route::post('notifications/{id}/read', [NotificationController::class, 'markRead']);
    Route::post('notifications/read-all', [NotificationController::class, 'markAllRead']);

    // رفع صور منفرد (مثل صورة البروفايل)
    Route::post('uploads', [UploadController::class, 'store']);
});
