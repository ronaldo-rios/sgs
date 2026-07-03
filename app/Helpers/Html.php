<?php

namespace App\Helpers;

/**
 * Output helpers for rendering user-controlled data safely into HTML.
 */
final class Html
{
    /**
     * Escape a value for safe output in HTML text and attribute contexts.
     * Use on any value the user can influence before echoing it in a view.
     */
    public static function esc(?string $value): string
    {
        return htmlspecialchars($value ?? '', ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
    }
}
