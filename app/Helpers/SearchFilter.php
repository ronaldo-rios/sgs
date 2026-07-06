<?php

namespace App\Helpers;

/**
 * Reusable LIKE search filter for listing queries.
 *
 * Columns are always developer-defined (never user input) and must be
 * unambiguous in the query. Each column gets its own bound placeholder
 * (:search0, :search1, ...) so it works with native prepared statements.
 */
final class SearchFilter
{
    public static function isActive(?string $term): bool
    {
        return trim((string) $term) !== '';
    }

    // Fragment to place inside WHERE, e.g. (name LIKE :search0 OR email LIKE :search1).
    public static function clause(?string $term, array $searchColumns): string
    {
        if (! self::isActive($term) || $searchColumns === []) {
            return '';
        }

        $likes = [];
        foreach (array_values($searchColumns) as $index => $column) {
            $likes[] = "{$column} LIKE :search{$index}";
        }

        return '(' . implode(' OR ', $likes) . ')';
    }

    // Placeholder => value map to bind, e.g. [':search0' => '%term%', ':search1' => '%term%'].
    public static function binds(?string $term, array $columns): array
    {
        if (! self::isActive($term) || $columns === []) {
            return [];
        }

        $value = '%' . trim((string) $term) . '%';
        $binds = [];
        foreach (array_values($columns) as $index => $column) {
            $binds[":search{$index}"] = $value;
        }

        return $binds;
    }

    // Suffix that keeps the current search across pagination links.
    public static function queryString(?string $term): string
    {
        return self::isActive($term) ? '?search=' . urlencode(trim((string) $term)) : '';
    }
}
