<?php
class Pluggy extends MY_Controller
{
    public function connectToken()
    {
        $this->load->library('PluggyService');

        $userId = 123;

        $token = $this->pluggyservice->gerarConnectToken($userId);

        header('Content-Type: text/plain');
        echo trim($token);
        exit;
    }

    public function saveItem()
    {
        $body = json_decode(file_get_contents("php://input"), true);

        if (empty($body['item'])) {
            echo json_encode([
                "ok" => false,
                "message" => "Item inválido"
            ]);
            return;
        }

        // aqui entra futuro model
        echo json_encode([
            "ok" => true,
            "itemId" => $body['item']['itemId'] ?? null
        ]);
    }
}