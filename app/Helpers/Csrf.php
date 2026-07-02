<?php

namespace App\Helpers;

/**
 * CSRF protection helper.
 *
 * Generates a per-session token, renders it as a hidden form field and
 * validates the token submitted on POST requests using a timing-safe compare.
 */
final class Csrf
{
    private const SESSION_KEY = '_csrf';
    private const FIELD_NAME = '_csrf';

    /** Return the current session token, creating one if it does not exist yet. */
    public static function token(): string
    {
        return $_SESSION[self::SESSION_KEY] ??= bin2hex(random_bytes(32));
    }

    /** Render the hidden input to be placed inside every <form>. */
    public static function field(): string
    {
        return '<input type="hidden" name="' . self::FIELD_NAME
            . '" value="' . self::token() . '">';
    }

    /** The POST field name that carries the token. */
    public static function fieldName(): string
    {
        return self::FIELD_NAME;
    }

    /** Validate the submitted token against the one stored in the session. */
    public static function isValid(?string $sentToken): bool
    {
        return is_string($sentToken)
            && isset($_SESSION[self::SESSION_KEY])
            && hash_equals($_SESSION[self::SESSION_KEY], $sentToken);
    }
}
