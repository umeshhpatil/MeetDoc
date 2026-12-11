<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/** Blocked accounts lose access even with a valid token. */
class EnsureActive
{
    public function handle(Request $request, Closure $next): Response
    {
        abort_if($request->user()?->status === 'blocked', 403, 'This account is blocked.');

        return $next($request);
    }
}
