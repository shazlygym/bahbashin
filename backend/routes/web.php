<?php

use App\Http\Controllers\Admin\AdminAuthController;
use App\Http\Controllers\Admin\AdminReportController;
use App\Http\Controllers\Admin\DashboardController;
use App\Http\Controllers\Admin\ModuleCrudController;
use App\Http\Controllers\Admin\UserController;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| لوحة تحكم الأدمن (Web - جلسة)
|--------------------------------------------------------------------------
*/

Route::prefix('admin')->name('admin.')->group(function () {

    // تسجيل الدخول
    Route::get('login', [AdminAuthController::class, 'showLogin'])->name('login');
    Route::post('login/send-code', [AdminAuthController::class, 'sendCode'])->name('login.send-code');
    Route::post('login/verify', [AdminAuthController::class, 'verifyCode'])->name('login.verify');
    Route::post('logout', [AdminAuthController::class, 'logout'])->name('logout');

    Route::middleware('admin.session')->group(function () {

        Route::get('/', [DashboardController::class, 'index'])->name('dashboard');

        // المستخدمين
        Route::get('users', [UserController::class, 'index'])->name('users');
        Route::post('users/{user}/toggle-block', [UserController::class, 'toggleBlock'])->name('users.toggle-block');
        Route::post('users/{user}/toggle-admin', [UserController::class, 'toggleAdmin'])->name('users.toggle-admin');

        // الإبلاغات
        Route::get('reports', [AdminReportController::class, 'index'])->name('reports');
        Route::post('reports/{report}/resolve', [AdminReportController::class, 'resolve'])->name('reports.resolve');
        Route::post('reports/{report}/delete-content', [AdminReportController::class, 'deleteContent'])->name('reports.delete-content');

        // موديولات المحتوى (CRUD عام من config/admin.php)
        Route::get('modules/{module}', [ModuleCrudController::class, 'index'])->name('module.index');
        Route::get('modules/{module}/create', [ModuleCrudController::class, 'create'])->name('module.create');
        Route::post('modules/{module}', [ModuleCrudController::class, 'store'])->name('module.store');
        Route::get('modules/{module}/{id}/edit', [ModuleCrudController::class, 'edit'])->name('module.edit');
        Route::post('modules/{module}/{id}', [ModuleCrudController::class, 'update'])->name('module.update');
        Route::delete('modules/{module}/{id}', [ModuleCrudController::class, 'destroy'])->name('module.destroy');
    });
});
