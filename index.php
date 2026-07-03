<?php

ob_start(); // Inicia o buffer de saída para manipular a saída antes de enviá-la para o navegador

ini_set('session.use_strict_mode', '1');
session_set_cookie_params([
    'httponly' => true,
    'samesite' => 'Lax',
    'secure'   => ! empty($_SERVER['HTTPS']),
]);
session_start();
ini_set('display_errors', 1);

require_once __DIR__ . '/vendor/autoload.php';

$home = new Core\ConfigController();
$home->loadPage();