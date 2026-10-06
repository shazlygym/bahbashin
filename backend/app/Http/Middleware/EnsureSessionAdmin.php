<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/** حماية صفحات لوحة تحكم الأدمن (جلسة الويب) */
class EnsureSessionAdmin
{
    public function handle(Request $request, Closure $next): Response
    {
        $adminId = $request->session()->get('admin_id');

        if (! $adminId) {
            return redirect()->route('admin.login');
        }

        $user = \App\Models\User::find($adminId);

        if (! $user || ! $user->isAdmin() || $user->is_blocked) {
            $request->session()->forget('admin_id');

            return redirect()->route('admin.login');
        }

        // جعل المستخدم الأدمن متاحًا في كل صفحات اللوحة
        $request->attributes->set('admin_user', $user);

        return $next($request);
    }
}
