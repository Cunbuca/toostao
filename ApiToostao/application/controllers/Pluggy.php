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
    public function disconnectBank()
    {
        $userToken = $this->validateToken();

        if ($userToken == null) {
            http_response_code(401);
            echo json_encode(["status" => false, "message" => "User is not authenticated"]);
            return;
        }

        $userId = $userToken->sub;

        $json = file_get_contents("php://input");
        $data = json_decode($json, true);

        if (!isset($data['itemId'])) {
            http_response_code(400);
            echo json_encode(["status" => false, "message" => "itemId is required"]);
            return;
        }

        // Both conditions ensure that users can only delete their own connections.
        $this->db->where('user_id', $userId);
        $this->db->where('item_id', $data['itemId']);
        $this->db->delete('pluggy_connections');

        header('Content-Type: application/json');
        echo json_encode([
            "status" => true,
            "removed" => $this->db->affected_rows() > 0
        ]);
    }

    public function status($itemId = null)
    {
        $userToken = $this->validateToken();

        if ($userToken == null) {
            http_response_code(401);
            echo json_encode(["status" => false, "message" => "User is not authenticated"]);
            return;
        }

        if (!$itemId) {
            http_response_code(400);
            echo json_encode(["status" => false, "message" => "itemId is required"]);
            return;
        }

        try {
            $item = $this->pluggyservice->getItemById($itemId);
        } catch (Exception $e) {
            http_response_code(502);
            echo json_encode(["status" => false, "message" => $e->getMessage()]);
            return;
        }

        header('Content-Type: application/json');
        echo json_encode(["status" => true, "item" => $item]);
    }

    public function getConnectedBanks()
    {
        $userToken = $this->validateToken();

        if ($userToken == null) {
            http_response_code(401);
            echo json_encode(["status" => false, "message" => "User is not authenticated"]);
            return;
        }

        $userId = $userToken->sub;

        $this->db->where('user_id', $userId);
        $connections = $this->db->get('pluggy_connections')->result();

        $banks = [];

        foreach ($connections as $connection) {
            try {
                $item = $this->pluggyservice->getItemById($connection->item_id);
            } catch (Exception $e) {
                // If a bank lookup fails, continue processing the others
                continue;
            }

            $connector = $item['connector'] ?? [];

            $banks[] = [
                "itemId" => $connection->item_id,
                "name" => $connector['name'] ?? 'Connected bank',
                "logoUrl" => $connector['imageUrl'] ?? null,
                "status" => $item['status'] ?? null,
            ];
        }

        header('Content-Type: application/json');
        echo json_encode([
            "status" => true,
            "banks" => $banks
        ]);
    }

    public function connectToken()
    {
        $userToken = $this->validateToken();

        if ($userToken == null) {

            http_response_code(401);

            echo json_encode([
                "status" => false,
                "message" => "User is not authenticated"
            ]);

            return;
        }


        $userId = $userToken->sub;


        $token = $this->pluggyservice->generateConnectToken($userId);


        header('Content-Type: application/json');

        echo json_encode([
            "connectToken" => trim($token)
        ]);
    }

    public function saveItem()
    {
        $userToken = $this->validateToken();

        if ($userToken == null) {

            http_response_code(401);

            echo json_encode([
                "status" => false,
                "message" => "User is not authenticated"
            ]);

            return;
        }


        $json = file_get_contents("php://input");

        $data = json_decode($json, true);


        if (!isset($data['item']['id'])) {

            http_response_code(400);

            echo json_encode([
                "status" => false,
                "message" => "Invalid item"
            ]);

            return;
        }


        $userId = $userToken->sub;

        $itemId = $data['item']['id'];


        $this->Toostao_model->savePluggyConnection([
            'user_id' => $userId,
            'item_id' => $itemId
        ]);


        echo json_encode([
            "success" => true
        ]);
    }
    public function accounts()
    {
        $userToken = $this->validateToken();

        if ($userToken == null) {
            http_response_code(401);
            echo json_encode([
                "status" => false,
                "message" => "User is not authenticated"
            ]);
            return;
        }

        $userId = $userToken->sub;

        // Get all saved connections for this user (they may have multiple banks)
        $this->db->where('user_id', $userId);
        $connections = $this->db->get('pluggy_connections')->result();

        if (empty($connections)) {
            http_response_code(404);
            echo json_encode([
                "status" => false,
                "message" => "No connections were found for this user"
            ]);
            return;
        }

        $allAccounts = [];

        foreach ($connections as $connection) {
            try {
                $accountsResult = $this->pluggyservice->getAccounts($connection->item_id);
            } catch (Exception $e) {
                // If a bank lookup fails, continue processing the other banks
                continue;
            }

            foreach (($accountsResult['results'] ?? []) as $account) {
                $account['itemId'] = $connection->item_id;
                $allAccounts[] = $account;
            }
        }

        header('Content-Type: application/json');
        echo json_encode([
            "status" => true,
            "accounts" => $allAccounts
        ]);
    }
    public function transactions($accountId = null)
    {
        $userToken = $this->validateToken();

        if ($userToken == null) {
            http_response_code(401);
            echo json_encode([
                "status" => false,
                "message" => "User is not authenticated"
            ]);
            return;
        }

        if (!$accountId) {
            http_response_code(400);
            echo json_encode([
                "status" => false,
                "message" => "accountId is required"
            ]);
            return;
        }

        try {
            $transactions = $this->pluggyservice->getTransactions($accountId);
        } catch (Exception $e) {
            http_response_code(502);
            echo json_encode([
                "status" => false,
                "message" => $e->getMessage()
            ]);
            return;
        }

        header('Content-Type: application/json');
        echo json_encode([
            "status" => true,
            "transactions" => $transactions['results'] ?? []
        ]);
    }
}