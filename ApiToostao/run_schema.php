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
    die("Connection error: " . $mysqli->connect_error);
}

echo "run toostao.sql (1)\n";
echo "delete all data (2)\n";
        
$res = trim(fgets(STDIN));
$confirmationWord = 'Railway';

if ($res === '2') {
    echo 'Enter "' . $confirmationWord . '" to delete the entire database: ';
    $confirmation = trim(fgets(STDIN));
    if ($confirmation === $confirmationWord) {
    $sql = "SET FOREIGN_KEY_CHECKS = 0; 
    DROP TABLE IF EXISTS password_reset_tokens, account_deletion_tokens, pluggy_connections, users, changepassword, conexoes_pluggy, deleteaccount; 
    SET FOREIGN_KEY_CHECKS = 1;";

    echo "Deleting the entire database!";
    } else {
        echo "Invalid input. Run the script again to retry.";
        exit;
    }
} else if ($res === '1') {
    $sql = file_get_contents(__DIR__ . '/toostao.sql');
} else {
    echo "Invalid input. Run the script again to retry.";
    exit;
}

if ($mysqli->multi_query($sql)) {
    do {
        if ($result = $mysqli->store_result()) {
            $result->free();
        }
    } while ($mysqli->more_results() && $mysqli->next_result());
    echo "SQL executed successfully!\n";
} else {
    echo "Error: " . $mysqli->error . "\n";
}

$mysqli->close();