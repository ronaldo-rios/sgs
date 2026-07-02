<?php

namespace Core;

use App\Helpers\Csrf;
use App\Helpers\Flash;
use App\Helpers\Redirect;
use Core\Config;
use Core\SlugControllerOrMethod;

class ConfigController 
{
    private const MAX_ROUTE_PATH_LENGTH = 512;

    private ?string $url;
    private array $urlArray;
    private string $urlController;
    private string $urlMethod;
    private string $urlParameter;
    private array $format;

    public function __construct()
    {
        $route = $this->routePathFromRequest();

        if ($route !== null && $route !== '') {
            $this->url = $route;
            $this->clearUrl();
            $this->urlArray = explode('/', $this->url);

            isset($this->urlArray[0]) 
                ? $this->urlController = SlugControllerOrMethod::slugController($this->urlArray[0])
                : $this->urlController = SlugControllerOrMethod::slugController(Config::CONTROLLER);

            isset($this->urlArray[1]) 
                ? $this->urlMethod = SlugControllerOrMethod::slugMethod($this->urlArray[1])
                : $this->urlMethod = SlugControllerOrMethod::slugMethod(Config::METHOD);

            isset($this->urlArray[2]) 
                ? $this->urlParameter = $this->urlArray[2]
                : $this->urlParameter = '';
        }
        else {
            $this->urlController = SlugControllerOrMethod::slugController(Config::CONTROLLER_ERROR);
            $this->urlMethod = SlugControllerOrMethod::slugMethod(Config::METHOD);
            $this->urlParameter = '';
        }
    }

    private function routePathFromRequest(): ?string
    {
        $path = parse_url($_SERVER['REQUEST_URI'] ?? '', PHP_URL_PATH);
        if (! is_string($path)) {
            return null;
        }

        $path = trim($path, '/');

        if ($path === '' || strcasecmp($path, 'index.php') === 0) {
            return null;
        }

        if (strlen($path) > self::MAX_ROUTE_PATH_LENGTH) {
            return null;
        }

        if (str_contains($path, "\0")) {
            return null;
        }

        if (str_contains(rawurldecode($path), '..')) {
            return null;
        }

        return $path;
    }

    public function loadPage(): void
    {
        $this->verifyCsrf();
        LoadPageLevels::load($this->urlController, $this->urlMethod, $this->urlParameter);
    }

    /**
     * Verify the CSRF token on every POST request before dispatching to any
     * controller. On failure the user is sent back to the originating page
     * (the form re-renders via GET) with an error message.
     */
    private function verifyCsrf(): void
    {
        if (($_SERVER['REQUEST_METHOD'] ?? 'GET') !== 'POST') {
            return;
        }

        if (Csrf::isValid($_POST[Csrf::fieldName()] ?? null)) {
            return;
        }

        Flash::danger('Sessão expirada ou requisição inválida. Recarregue a página e tente novamente.');
        $path = trim((string) parse_url($_SERVER['REQUEST_URI'] ?? '', PHP_URL_PATH), '/');
        Redirect::to($path !== '' && strcasecmp($path, 'index.php') !== 0 ? $path : 'login/index');
    }

    /**
     * This method is responsible for cleaning the URL:
     * @return void
     */
    private function clearUrl(): void
    {
        $this->url = strip_tags($this->url);
        $this->url = trim($this->url);
        $this->url = rtrim($this->url, '/');
        $this->format['a'] = 'ÀÁÂÃÄÅÆÇÈÉÊËÌÍÎÏÐÑÒÓÔÕÖØÙÚÛÜüÝÞßàáâãäåæçèéêëìíîïðñòóôõöøùúûýýþÿRr"!@#$%&*()_-+={[}]?;:.,\\\'<>°ºª ';
        $this->format['b'] = 'aaaaaaaceeeeiiiidnoooooouuuuuybsaaaaaaaceeeeiiiidnoooooouuuyybyRr------------------------------------
        -------------------------------------------------------------';
        $this->url = strtr(
            mb_convert_encoding($this->url, 'ISO-8859-1', 'UTF-8'), 
            mb_convert_encoding($this->format['a'], 'ISO-8859-1', 'UTF-8'), 
            $this->format['b']
        );
    }

}