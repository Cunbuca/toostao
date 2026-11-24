<?php
require_once __DIR__ . '/vendor/autoload.php';

$env = parse_ini_file(__DIR__ . '/.env');

if ($env) {
    foreach ($env as $key => $value) {
        putenv("$key=$value");
        $_ENV[$key] = $value;
    }
}

define('HOST_NAME', $_ENV['HOST_NAME']);
define('USER_NAME', $_ENV['USER_NAME']);
define('PASSWORD', $_ENV['PASSWORD']);
define('DATA_BASE', $_ENV['DATA_BASE']);
define('PORT', $_ENV['PORT']);

$host = HOST_NAME;
$port = PORT;
$user = USER_NAME;
$pass = PASSWORD;
$db   = DATA_BASE;

$mysqli = new mysqli($host, $user, $pass, $db, $port);

if ($mysqli->connect_error) {
    die("Connection error: " . $mysqli->connect_error);
}

echo "run toostao.sql   (1)\n";
echo "delete all data   (2)\n";
echo "SHOW TABLES       (3)\n";
echo "SELECT * FROM ... (4)\n";

$res = trim(fgets(STDIN));
$confirmationWord = 'Railway';

switch ($res) {
    case 4:
        $table = trim(fgets(STDIN));
        $result = $mysqli->query("SELECT * FROM `" . $mysqli->real_escape_string($table) . "`");
        printTable($result);
        $result->free();
        $mysqli->close();
        exit;
    case 3:
        $sql = "SHOW TABLES";
        break;
    case 2:
        echo 'Enter "' . $confirmationWord . '" to delete the entire database: ';
        $confirmation = trim(fgets(STDIN));
        if ($confirmation === $confirmationWord) {
            $sql = "SET FOREIGN_KEY_CHECKS = 0; 
    DROP TABLE IF EXISTS registroslogin, password_reset_tokens, account_deletion_tokens, pluggy_connections, users, changepassword, conexoes_pluggy, deleteaccount; 
    SET FOREIGN_KEY_CHECKS = 1;";

            echo "Deleting the entire database!";
        } else {
            echo "Invalid input. Run the script again to retry.";
            exit;
        }
        break;
    case 1:
        $sql = file_get_contents(__DIR__ . '/toostao.sql');
        break;
    default:
        echo "Invalid input. Run the script again to retry.";
        exit;
}

if ($mysqli->multi_query($sql)) {
    echo "SQL executed successfully!\n";
    do {
        if ($result = $mysqli->store_result()) {
            printTable($result);
            $result->free();
        }
    } while ($mysqli->more_results() && $mysqli->next_result());
} else {
    echo "Error: " . $mysqli->error . "\n";
}

function printTable(mysqli_result $result): void
{
    $rows = $result->fetch_all(MYSQLI_ASSOC);

    if (empty($rows)) {
        echo "(sem resultados)\n";
        return;
    }

    // Calcula a largura de cada coluna
    $widths = [];
    foreach (array_keys($rows[0]) as $col) {
        $widths[$col] = mb_strlen($col);
    }
    foreach ($rows as $row) {
        foreach ($row as $col => $val) {
            $widths[$col] = max($widths[$col], mb_strlen((string) ($val ?? 'NULL')));
        }
    }

    // Linha separadora
    $sep = '+';
    foreach ($widths as $w) {
        $sep .= str_repeat('-', $w + 2) . '+';
    }

    // Cabeçalho
    echo $sep . "\n|";
    foreach ($widths as $col => $w) {
        echo ' ' . str_pad($col, $w) . ' |';
    }
    echo "\n" . $sep . "\n";

    // Linhas
    foreach ($rows as $row) {
        echo '|';
        foreach ($row as $col => $val) {
            echo ' ' . str_pad((string) ($val ?? 'NULL'), $widths[$col]) . ' |';
        }
        echo "\n";
    }

    echo $sep . "\n";
    echo count($rows) . " linha(s)\n";
}

$mysqli->close();
