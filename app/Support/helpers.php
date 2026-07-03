<?php

/**
 * Global helper functions for the view layer.
 * Loaded explicitly from index.php (not PSR-4, since these are functions).
 */

use App\Helpers\Html;

if (! function_exists('esc')) {
    /**
     * Escape user-controlled data for safe output in HTML.
     * Thin global shortcut for App\Helpers\Html::esc(), meant for views.
     */
    function esc(?string $value): string
    {
        return Html::esc($value);
    }
}
