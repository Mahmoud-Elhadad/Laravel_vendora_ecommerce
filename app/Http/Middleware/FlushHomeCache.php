<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Symfony\Component\HttpFoundation\Response;

class FlushHomeCache
{
    /**
     * Cached queries behind the home page. They are cached for an hour in
     * EcommController::display_home(), so any write (product or category
     * created, edited or deleted, or a cart changing sold quantities) has to
     * drop them or the home page keeps showing the old list until the TTL ends.
     */
    public const KEYS = ['products.latest', 'best_products_sold', 'all_categories'];

    public function handle(Request $request, Closure $next): Response
    {
        $response = $next($request);

        if (! $request->isMethodSafe()) {
            foreach (self::KEYS as $key) {
                Cache::forget($key);
            }
        }

        return $response;
    }
}
