<?php

namespace App\Mail;

use App\Helpers\ConvertToCapitularString;
use App\Helpers\Html;

/**
 * Fluent builder for transactional e-mail content.
 *
 * Callers pass the message pieces (greeting, lines, link) and get both the
 * HTML body (wrapped in a minimal, valid layout) and the plain text
 * alternative from the same data, avoiding duplicated markup in the Models.
 */
final class EmailBuilder
{
    private ?string $name = null;
    private array $lines = [];
    private ?string $url = null;

    public static function make(): self
    {
        return new self();
    }

    public function greeting(string $name): self
    {
        $this->name = ConvertToCapitularString::format($name);
        return $this;
    }

    public function line(string $text): self
    {
        $this->lines[] = $text;
        return $this;
    }

    public function link(string $url): self
    {
        $this->url = $url;
        return $this;
    }

    public function html(): string
    {
        $body = '';

        if ($this->name !== null) {
            $body .= '<p style="margin:0 0 16px;">Olá, <strong>' . Html::esc($this->name) . '</strong>!</p>';
        }

        foreach ($this->lines as $line) {
            $body .= '<p style="margin:0 0 16px;">' . Html::esc($line) . '</p>';
        }

        if ($this->url !== null) {
            $url = Html::esc($this->url);
            $body .= '<p style="margin:0 0 24px;"><a href="' . $url . '" style="color:#2563eb; word-break:break-all;">' . $url . '</a></p>';
        }

        return $this->wrap($body);
    }

    public function text(): string
    {
        $parts = [];

        if ($this->name !== null) {
            $parts[] = "Olá, {$this->name}!";
        }

        foreach ($this->lines as $line) {
            $parts[] = $line;
        }

        if ($this->url !== null) {
            $parts[] = $this->url;
        }

        return implode("\n\n", $parts) . "\n";
    }

    private function wrap(string $body): string
    {
        return '<!DOCTYPE html>'
            . '<html lang="pt-BR"><head><meta charset="UTF-8">'
            . '<meta name="viewport" content="width=device-width, initial-scale=1.0"></head>'
            . '<body style="margin:0; padding:24px; background-color:#f4f4f7; font-family:Arial, Helvetica, sans-serif; color:#333333; font-size:16px; line-height:1.6;">'
            . '<div style="max-width:600px; margin:0 auto; background-color:#ffffff; border-radius:8px; padding:32px;">'
            . $body
            . '</div></body></html>';
    }
}
