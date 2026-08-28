<?php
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

        // where duplo garante que só apaga se o banco for do próprio usuário
        $this->db->where('user_id', $userId);
        $this->db->where('item_id', $data['itemId']);
        $this->db->delete('conexoes_pluggy');

        header('Content-Type: application/json');
        echo json_encode([
            "status" => true,
            "removido" => $this->db->affected_rows() > 0
        ]);
    }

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
                // se um banco falhar ao consultar, não derruba os outros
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
        echo json_encode([
            "status" => true,
            "bancos" => $bancos
        ]);
    }

    public function connectToken()
    {
        $usuario = $this->validarToken();

        if ($usuario == null) {

            http_response_code(401);

            echo json_encode([
                "status" => false,
                "mensagem" => "Usuário não autenticado"
            ]);

            return;
        }


        $userId = $usuario->sub;


        $token = $this->pluggyservice->gerarConnectToken($userId);


        header('Content-Type: application/json');

        echo json_encode([
            "connectToken" => trim($token)
        ]);
    }

    public function saveItem()
    {
        $usuario = $this->validarToken();

        if ($usuario == null) {

            http_response_code(401);

            echo json_encode([
                "status" => false,
                "mensagem" => "Usuário não autenticado"
            ]);

            return;
        }


        $json = file_get_contents("php://input");

        $data = json_decode($json, true);


        if (!isset($data['item']['id'])) {

            http_response_code(400);

            echo json_encode([
                "status" => false,
                "mensagem" => "Item inválido"
            ]);

            return;
        }


        $userId = $usuario->sub;

        $itemId = $data['item']['id'];


        $this->Toostao_model->salvarItemPluggy(
            $userId,
            $itemId
        );


        echo json_encode([
            "success" => true
        ]);
    }
    public function contas()
    {
        $usuario = $this->validarToken();

        if ($usuario == null) {
            http_response_code(401);
            echo json_encode([
                "status" => false,
                "mensagem" => "Usuário não autenticado"
            ]);
            return;
        }

        $userId = $usuario->sub;

        // busca TODAS as conexões salvas desse usuário (pode ter mais de um banco)
        $this->db->where('user_id', $userId);
        $conexoes = $this->db->get('conexoes_pluggy')->result();

        if (empty($conexoes)) {
            http_response_code(404);
            echo json_encode([
                "status" => false,
                "mensagem" => "Nenhuma conexão encontrada para este usuário"
            ]);
            return;
        }

        $todasContas = [];

        foreach ($conexoes as $conexao) {
            try {
                $resultado = $this->pluggyservice->buscarContas($conexao->item_id);
            } catch (Exception $e) {
                // se um banco falhar, não derruba os outros — só pula esse
                continue;
            }

            foreach (($resultado['results'] ?? []) as $conta) {
                $conta['itemId'] = $conexao->item_id;
                $todasContas[] = $conta;
            }
        }

        header('Content-Type: application/json');
        echo json_encode([
            "status" => true,
            "contas" => $todasContas
        ]);
    }
    public function transacoes($accountId = null)
    {
        $usuario = $this->validarToken();

        if ($usuario == null) {
            http_response_code(401);
            echo json_encode([
                "status" => false,
                "mensagem" => "Usuário não autenticado"
            ]);
            return;
        }

        if (!$accountId) {
            http_response_code(400);
            echo json_encode([
                "status" => false,
                "mensagem" => "accountId é obrigatório"
            ]);
            return;
        }

        try {
            $transacoes = $this->pluggyservice->buscarTransacoes($accountId);
        } catch (Exception $e) {
            http_response_code(502);
            echo json_encode([
                "status" => false,
                "mensagem" => $e->getMessage()
            ]);
            return;
        }

        header('Content-Type: application/json');
        echo json_encode([
            "status" => true,
            "transacoes" => $transacoes['results'] ?? []
        ]);
    }
}