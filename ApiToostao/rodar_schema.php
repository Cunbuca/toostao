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

echo "rodar toostao.sql (1)\n";
echo "deletar tudo (2)\n";
        
$res = trim(fgets(STDIN));
$palavra = "Railway";

if ($res == "2"){
    echo "Digite: \"" . $palavra . "\" para deletar todo o Banco de Dados: ";
    $res2 = trim(fgets(STDIN));
    if ($res2 == $palavra){
    $sql = "SET FOREIGN_KEY_CHECKS = 0; 
    DROP TABLE IF EXISTS changepassword, deleteaccount, conexoes_pluggy, users; 
    SET FOREIGN_KEY_CHECKS = 1;";

    echo "Deletando todo o banco!!";
    }else{
        echo "digitou errado execute o arquivo de novo para tentar novamente";
        exit;
    }
}else if($res == "1"){
    $sql = file_get_contents(__DIR__ . '/toostao.sql');
}else{
    echo "digitou errado execute o arquivo de novo para tentar novamente";
    exit;
}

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