<?php

namespace App\Adms\Controllers;

use App\Helpers\Flash;
use App\Helpers\Redirect;

class Logout
{
    public function index(): void
    {
        $_SESSION = [];

        if (ini_get('session.use_cookies')) {
            $params = session_get_cookie_params();
            setcookie(session_name(), '', [
                'expires'  => time() - 42000,
                'path'     => $params['path'],
                'domain'   => $params['domain'],
                'secure'   => $params['secure'],
                'httponly' => $params['httponly'],
                'samesite' => $params['samesite'] ?: 'Lax',
            ]);
        }

        session_destroy();
        session_start();

        Flash::info("Logout realizado com sucesso!");
        Redirect::to("login/index");
    }
}
