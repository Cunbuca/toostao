<?php
defined('BASEPATH') OR exit('No direct script access allowed');

class Debugenv extends CI_Controller {
    public function index() {
        header('Content-Type: text/plain');
        echo 'HOST_NAME = ' . var_export(getenv('HOST_NAME'), true) . "\n";
        echo 'host em database.php = ' . var_export($GLOBALS['db']['default']['hostname'] ?? null, true) . "\n";
    }
}