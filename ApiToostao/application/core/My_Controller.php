<?php
defined('BASEPATH') OR exit('No direct script access allowed');
define('JWT_SECRET', $_ENV['JWT_SECRET']);

use Firebase\JWT\JWT;
use Firebase\JWT\Key;
use Firebase\JWT\ExpiredException;
require_once FCPATH . '../vendor/autoload.php';
class MY_Controller extends CI_Controller
{
    public function __construct()
    {
        parent::__construct();

        header("Access-Control-Allow-Origin: *");
        header("Access-Control-Allow-Headers: Content-Type, Authorization");
        header("Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS");

        if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
            http_response_code(200);
            exit();
        }
    }


    protected function validarToken()
    {
        $headers = getallheaders();

        if (!isset($headers['Authorization']) && !isset($headers['authorization'])) {
            return null;
        }


        $authHeader = $headers['Authorization'] ?? $headers['authorization'];

        $token = str_replace('Bearer ', '', $authHeader);


        try {

            $decoded = JWT::decode(
                $token,
                new Key(JWT_SECRET, 'HS256')
            );

            return $decoded;


        } catch (ExpiredException $e) {

            http_response_code(401);

            echo json_encode([
                "status" => false,
                "mensagem" => "Token expirado"
            ]);

            exit;


        } catch (Exception $e) {

            http_response_code(401);

            echo json_encode([
                "status" => false,
                "mensagem" => "Token invalido"
            ]);

            exit;
        }
    }
}