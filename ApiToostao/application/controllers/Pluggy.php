<?php
defined('BASEPATH') OR exit('No direct script access allowed');

use OpenApi\Attributes as OA;

#[OA\Info(
    title: "Toostão API — Pluggy (Open Finance)",
    version: "1.0.0",
    description: "Endpoints da API Toostão integrados com a Pluggy."
)]
#[OA\Server(url: "http://localhost/toostao/ApiToostao/index.php", description: "Servidor Local")]
#[OA\SecurityScheme(securityScheme: "bearerAuth", type: "http", scheme: "bearer", bearerFormat: "JWT")]
class Pluggy extends MY_Controller
{
    public function __construct()
    {
        parent::__construct();

        header("Access-Control-Allow-Origin: *");
        header("Access-Control-Allow-Headers: Content-Type");
        header("Access-Control-Allow-Methods: GET, POST, OPTIONS");

        if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
            exit;
        }
        $this->load->library('PluggyService');
        $this->load->model('Toostao_model');
        $this->load->database();
    }

    #[OA\Post(
        path: "/Pluggy/desconectarBanco",
        summary: "Remove a conexão de um banco específico do usuário",
        security: [["bearerAuth" => []]],
        tags: ["Pluggy"],
        responses: [
            new OA\Response(response: 200, description: "Resultado da tentativa de desconexão"),
            new OA\Response(response: 400, description: "itemId ausente"),
            new OA\Response(response: 401, description: "Não autenticado")
        ]
    )]
    public function desconectarBanco()
    {
        $usuario = $this->validarToken();

        if ($usuario == null) {
            http_response_code(401);
            echo json_encode(["status" => false, "mensagem" => "Usuário não autenticado"]);
            return;
        }

        $userId = $usuario->sub;
        $json = file_get_contents("php://input");
        $data = json_decode($json, true);

        if (!isset($data['itemId'])) {
            http_response_code(400);
            echo json_encode(["status" => false, "mensagem" => "itemId é obrigatório"]);
            return;
        }

        $this->db->where('user_id', $userId);
        $this->db->where('item_id', $data['itemId']);
        $this->db->delete('conexoes_pluggy');

        header('Content-Type: application/json');
        echo json_encode([
            "status" => true,
            "removido" => $this->db->affected_rows() > 0
        ]);
    }

    #[OA\Post(
        path: "/Pluggy/status/{itemId}",
        summary: "Consulta o status de uma conexão",
        security: [["bearerAuth" => []]],
        tags: ["Pluggy"],
        parameters: [
            new OA\Parameter(name: "itemId", in: "path", required: true)
        ],
        responses: [
            new OA\Response(response: 200, description: "Status retornado com sucesso"),
            new OA\Response(response: 400, description: "itemId ausente"),
            new OA\Response(response: 401, description: "Não autenticado")
        ]
    )]
    public function status($itemId = null)
    {
        $usuario = $this->validarToken();

        if ($usuario == null) {
            http_response_code(401);
            echo json_encode(["status" => false, "mensagem" => "Usuário não autenticado"]);
            return;
        }

        if (!$itemId) {
            http_response_code(400);
            echo json_encode(["status" => false, "mensagem" => "itemId é obrigatório"]);
            return;
        }

        try {
            $item = $this->pluggyservice->verificarItem($itemId);
        } catch (Exception $e) {
            http_response_code(502);
            echo json_encode(["status" => false, "mensagem" => $e->getMessage()]);
            return;
        }

        header('Content-Type: application/json');
        echo json_encode(["status" => true, "item" => $item]);
    }

    #[OA\Post(
        path: "/Pluggy/bancosVinculados",
        summary: "Lista os bancos conectados pelo usuário",
        security: [["bearerAuth" => []]],
        tags: ["Pluggy"],
        responses: [
            new OA\Response(response: 200, description: "Lista de bancos"),
            new OA\Response(response: 401, description: "Não autenticado")
        ]
    )]
    public function bancosVinculados()
    {
        $usuario = $this->validarToken();

        if ($usuario == null) {
            http_response_code(401);
            echo json_encode(["status" => false, "mensagem" => "Usuário não autenticado"]);
            return;
        }

        $userId = $usuario->sub;
        $this->db->where('user_id', $userId);
        $conexoes = $this->db->get('conexoes_pluggy')->result();

        $bancos = [];
        foreach ($conexoes as $conexao) {
            try {
                $item = $this->pluggyservice->verificarItem($conexao->item_id);
            } catch (Exception $e) {
                continue;
            }

            $connector = $item['connector'] ?? [];
            $bancos[] = [
                "itemId" => $conexao->item_id,
                "nome" => $connector['name'] ?? 'Banco conectado',
                "logoUrl" => $connector['imageUrl'] ?? null,
                "status" => $item['status'] ?? null,
            ];
        }

        header('Content-Type: application/json');
        echo json_encode(["status" => true, "bancos" => $bancos]);
    }

    #[OA\Post(
        path: "/Pluggy/connectToken",
        summary: "Gera o connect token para o widget",
        security: [["bearerAuth" => []]],
        tags: ["Pluggy"],
        responses: [
            new OA\Response(response: 200, description: "Token gerado"),
            new OA\Response(response: 401, description: "Não autenticado")
        ]
    )]
    public function connectToken()
    {
        $usuario = $this->validarToken();

        if ($usuario == null) {
            http_response_code(401);
            echo json_encode(["status" => false, "mensagem" => "Usuário não autenticado"]);
            return;
        }

        $userId = $usuario->sub;
        $token = $this->pluggyservice->gerarConnectToken($userId);

        header('Content-Type: application/json');
        echo json_encode(["connectToken" => trim($token)]);
    }

    #[OA\Post(
        path: "/Pluggy/saveItem",
        summary: "Salva a conexão de um banco recém-conectado",
        security: [["bearerAuth" => []]],
        tags: ["Pluggy"],
        responses: [
            new OA\Response(response: 200, description: "Conexão salva"),
            new OA\Response(response: 401, description: "Não autenticado")
        ]
    )]
    public function saveItem()
    {
        $usuario = $this->validarToken();

        if ($usuario == null) {
            http_response_code(401);
            echo json_encode(["status" => false, "mensagem" => "Usuário não autenticado"]);
            return;
        }

        $json = file_get_contents("php://input");
        $data = json_decode($json, true);

        if (!isset($data['item']['id'])) {
            http_response_code(400);
            echo json_encode(["status" => false, "mensagem" => "Item inválido"]);
            return;
        }

        $userId = $usuario->sub;
        $itemId = $data['item']['id'];

        $this->Toostao_model->salvarItemPluggy($userId, $itemId);

        echo json_encode(["success" => true]);
    }

    #[OA\Post(
        path: "/Pluggy/contas",
        summary: "Lista as contas salvas do usuário",
        security: [["bearerAuth" => []]],
        tags: ["Pluggy"],
        responses: [
            new OA\Response(response: 200, description: "Lista de contas"),
            new OA\Response(response: 401, description: "Não autenticado"),
            new OA\Response(response: 404, description: "Nenhuma conexão encontrada")
        ]
    )]
    public function contas()
    {
        $usuario = $this->validarToken();

        if ($usuario == null) {
            http_response_code(401);
            echo json_encode(["status" => false, "mensagem" => "Usuário não autenticado"]);
            return;
        }

        $userId = $usuario->sub;
        $this->db->where('user_id', $userId);
        $conexoes = $this->db->get('conexoes_pluggy')->result();

        if (empty($conexoes)) {
            http_response_code(404);
            echo json_encode(["status" => false, "mensagem" => "Nenhuma conexão encontrada para este usuário"]);
            return;
        }

        $todasContas = [];
        foreach ($conexoes as $conexao) {
            try {
                $resultado = $this->pluggyservice->buscarContas($conexao->item_id);
            } catch (Exception $e) {
                continue;
            }

            foreach (($resultado['results'] ?? []) as $conta) {
                $conta['itemId'] = $conexao->item_id;
                $todasContas[] = $conta;
            }
        }

        header('Content-Type: application/json');
        echo json_encode(["status" => true, "contas" => $todasContas]);
    }

    #[OA\Post(
        path: "/Pluggy/transacoes/{accountId}",
        summary: "Lista as transações de uma conta",
        security: [["bearerAuth" => []]],
        tags: ["Pluggy"],
        parameters: [
            new OA\Parameter(name: "accountId", in: "path", required: true)
        ],
        responses: [
            new OA\Response(response: 200, description: "Lista de transações"),
            new OA\Response(response: 400, description: "accountId ausente"),
            new OA\Response(response: 401, description: "Não autenticado")
        ]
    )]
    public function transacoes($accountId = null)
    {
        $usuario = $this->validarToken();

        if ($usuario == null) {
            http_response_code(401);
            echo json_encode(["status" => false, "mensagem" => "Usuário não autenticado"]);
            return;
        }

        if (!$accountId) {
            http_response_code(400);
            echo json_encode(["status" => false, "mensagem" => "accountId é obrigatório"]);
            return;
        }

        try {
            $transacoes = $this->pluggyservice->buscarTransacoes($accountId);
        } catch (Exception $e) {
            http_response_code(502);
            echo json_encode(["status" => false, "mensagem" => $e->getMessage()]);
            return;
        }

        header('Content-Type: application/json');
        echo json_encode(["status" => true, "transacoes" => $transacoes['results'] ?? []]);
    }
}