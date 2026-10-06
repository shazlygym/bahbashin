<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class EnsureUserIsAdmin
{
    public function handle(Request $request, Closure $next): Response
    {
        if (! $request->user() || ! $request->user()->isAdmin()) {
            abort(response()->json([
                'message' => 'هذا الإجراء متاح للإدارة فقط.',
            ], 403));
        }

        return $next($request);
    }
}
