<?php
defined('BASEPATH') OR exit('No direct script access allowed');

use Firebase\JWT\JWT;
use Firebase\JWT\Key;
use Firebase\JWT\ExpiredException;

if (!defined('JWT_SECRET')) {
    define('JWT_SECRET', $_ENV['JWT_SECRET'] ?? getenv('JWT_SECRET') ?: '');
}

class MY_Controller extends CI_Controller
{
    public function __construct()
    {
        parent::__construct();

        header("Access-Control-Allow-Origin: *");
        header("Access-Control-Allow-Headers: Content-Type, Authorization");
        header("Access-Control-Allow-Methods: GET, POST, PUT, PATCH, DELETE, OPTIONS");

        if (($_SERVER['REQUEST_METHOD'] ?? '') === 'OPTIONS') {
            http_response_code(204);
            exit;
        }
    }

    protected function validarToken()
    {
        $headers = function_exists('getallheaders') ? getallheaders() : [];
        $authHeader = $headers['Authorization'] ?? $headers['authorization']
            ?? ($_SERVER['HTTP_AUTHORIZATION'] ?? '');

        if (!$authHeader || stripos($authHeader, 'Bearer ') !== 0) {
            return null;
        }

        $token = trim(substr($authHeader, 7));
        if ($token === '' || JWT_SECRET === '') {
            http_response_code(401);
            echo json_encode([
                "status" => false,
                "message" => "Token inválido ou configuração JWT ausente"
            ]);
            exit;
        }

        try {
            return JWT::decode($token, new Key(JWT_SECRET, 'HS256'));
        } catch (ExpiredException $e) {
            http_response_code(401);
            echo json_encode(["status" => false, "message" => "Token expirado"]);
            exit;
        } catch (Throwable $e) {
            http_response_code(401);
            echo json_encode(["status" => false, "message" => "Token inválido"]);
            exit;
        }
    }
}
