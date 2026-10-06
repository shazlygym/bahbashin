<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class EnsureNotBlocked
{
    public function handle(Request $request, Closure $next): Response
    {
        if ($request->user() && $request->user()->is_blocked) {
            abort(response()->json([
                'message' => 'تم إيقاف حسابك مؤقتًا. تواصل مع إدارة التطبيق.',
            ], 403));
        }

        return $next($request);
    }
}
