<?php

// 1. Inclui o caminho da API no include_path (resolve requires relativos como 'src/Exception.php')
set_include_path(get_include_path() . PATH_SEPARATOR . __DIR__ . '/ApiToostao');

// 2. Constantes globais do CodeIgniter
if (!defined('FCPATH')) {
    define('FCPATH', __DIR__ . '/ApiToostao/');
}
if (!defined('APPPATH')) {
    define('APPPATH', __DIR__ . '/ApiToostao/application/');
}
if (!defined('BASEPATH')) {
    define('BASEPATH', __DIR__ . '/ApiToostao/system/');
}

// 3. Variáveis de ambiente esperadas
$_ENV['JWT_SECRET'] = $_ENV['JWT_SECRET'] ?? 'mock_jwt_secret_para_swagger';
$_SERVER['JWT_SECRET'] = $_SERVER['JWT_SECRET'] ?? 'mock_jwt_secret_para_swagger';

// 4. Autoload do Composer
require_once __DIR__ . '/vendor/autoload.php';

// 5. Mock da classe base do CI
if (!class_exists('CI_Controller')) {
    class CI_Controller {}
}

// 6. Autoloader customizado para encontrar automaticamente Controllers, Core e Models
spl_autoload_register(function ($class) {
    $dirs = [
        __DIR__ . '/ApiToostao/application/core/',
        __DIR__ . '/ApiToostao/application/controllers/',
        __DIR__ . '/ApiToostao/application/models/',
    ];

    foreach ($dirs as $dir) {
        $file = $dir . $class . '.php';
        if (file_exists($file)) {
            require_once $file;
            return true;
        }
    }
    return false;
});