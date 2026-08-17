<?php
$host = "127.0.0.1";
$port = 51166;
$user = "root";
$pass = "FLcEcKcJsGYfMaLmuZBjJVrOIywHOHEz";
$db   = "railway";

$mysqli = new mysqli($host, $user, $pass, $db, $port);

if ($mysqli->connect_error) {
    die("Erro na conexão: " . $mysqli->connect_error);
}

$sql = file_get_contents(__DIR__ . '/toostao.sql');

if ($mysqli->multi_query($sql)) {
    do {
        if ($result = $mysqli->store_result()) {
            $result->free();
        }
    } while ($mysqli->more_results() && $mysqli->next_result());
    echo "Tabelas criadas com sucesso!\n";
} else {
    echo "Erro: " . $mysqli->error . "\n";
}

$mysqli->close();