<?php
// router.php - simulates CI3 .htaccess behavior for PHP's built-in server
$uri = urldecode(parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH));

if ($uri !== '/' && file_exists(__DIR__ . $uri)) {
    return false; // Let PHP serve static files normally (CSS, JS, images).
}

$_SERVER['SCRIPT_NAME'] = '/index.php';
require __DIR__ . '/index.php';