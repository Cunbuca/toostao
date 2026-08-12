<?php
// router.php - simula o comportamento do .htaccess do CI3 pro servidor embutido do PHP
$uri = urldecode(parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH));

if ($uri !== '/' && file_exists(__DIR__ . $uri)) {
    return false; // deixa o PHP servir arquivos estáticos normalmente (css, js, imagens)
}

$_SERVER['SCRIPT_NAME'] = '/index.php';
require __DIR__ . '/index.php';