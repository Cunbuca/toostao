<?php
require_once __DIR__ . '/vendor/autoload.php';

$env = parse_ini_file(__DIR__ . '/.env');

if ($env) {
	foreach ($env as $key => $value) {
		putenv("$key=$value");
		$_ENV[$key] = $value;
	}
}

define('PASSWORD_SERVER', $_ENV['PASSWORD_SERVER']);

$host = "altaria.proxy.rlwy.net";
$port = 50495;
$user = "root";
$pass = PASSWORD_SERVER;
$db   = "railway";

$mysqli = new mysqli($host, $user, $pass, $db, $port);

if ($mysqli->connect_error) {
    die("Erro na conexão: " . $mysqli->connect_error);
}
/*
$sql = "SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS changepassword, conexoes_pluggy, users;
SET FOREIGN_KEY_CHECKS = 1;";
*/
$sql = file_get_contents(__DIR__ . '/toostao.sql');

if ($mysqli->multi_query($sql)) {
    do {
        if ($result = $mysqli->store_result()) {
            $result->free();
        }
    } while ($mysqli->more_results() && $mysqli->next_result());
    echo "SQL Executado com sucesso!\n";
} else {
    echo "Erro: " . $mysqli->error . "\n";
}

$mysqli->close();