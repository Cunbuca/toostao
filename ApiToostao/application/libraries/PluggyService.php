<?php
defined('BASEPATH') OR exit('No direct script access allowed');

class PluggyService
{
    private $baseUrl;
    private $clientId;
    private $clientSecret;
    private $accessToken;
    public function verificarItem($itemId)
    {
        return $this->request('GET', '/items/' . $itemId);
    }

    public function __construct()
    {
        $this->baseUrl = 'https://api.pluggy.ai';
        $this->clientId = getenv('CLIENT_ID');
        $this->clientSecret = getenv('CLIENT_SECRET');

        if (!$this->clientId || !$this->clientSecret) {
            throw new Exception('Credenciais da Pluggy não configuradas');
        }

        $this->accessToken = null;
    }

    /*
    |--------------------------------------------------------------------------
    | AUTH (Access Token interno da Pluggy)
    |--------------------------------------------------------------------------
    */
    public function autenticar()
    {
        $this->accessToken = $this->gerarAccessToken();
    }
    private function gerarAccessToken()
    {
        $response = $this->request('POST', '/auth', [
            'clientId' => $this->clientId,
            'clientSecret' => $this->clientSecret
        ], false);

        if (!isset($response['apiKey'])) {
            throw new Exception('Falha ao obter API Key da Pluggy');
        }

        return $response['apiKey'];
    }

    /*
    |--------------------------------------------------------------------------
    | CONNECT TOKEN
    |--------------------------------------------------------------------------
    */

    public function gerarConnectToken($userId)
    {
        $response = $this->request('POST', '/connect_token', [
            'clientUserId' => $userId
        ]);

        if (!isset($response['accessToken'])) {
            throw new Exception('Erro ao gerar connect token');
        }

        return $response['accessToken'];
    }

    /*
    |--------------------------------------------------------------------------
    | ITEMS (CONTAS CONECTADAS)
    |--------------------------------------------------------------------------
    */

    public function buscarItens($userId)
    {
        return $this->request('GET', '/items?clientUserId=' . $userId);
    }

    public function buscarItemPorId($itemId)
    {
        return $this->request('GET', '/items/' . $itemId);
    }

    /*
    |--------------------------------------------------------------------------
    | ACCOUNTS
    |--------------------------------------------------------------------------
    */

    public function buscarContas($itemId)
    {
        return $this->request('GET', '/accounts?itemId=' . $itemId);
    }

    /*
    |--------------------------------------------------------------------------
    | TRANSACTIONS
    |--------------------------------------------------------------------------
    */

    public function buscarTransacoes($accountId, $cursor = null)
    {
        $endpoint = '/v2/transactions?accountId=' . $accountId;

        if ($cursor) {
            $endpoint .= '&after=' . urlencode($cursor);
        }

        return $this->request('GET', $endpoint);
    }

    /*
    |--------------------------------------------------------------------------
    | CORE REQUEST (núcleo da integração)
    |--------------------------------------------------------------------------
    */

    private function request($method, $endpoint, $body = null, $useAuth = true)
    {
        if ($useAuth && !$this->accessToken) {
            $this->autenticar();
        }
        $url = $this->baseUrl . $endpoint;

        $headers = [
            'Content-Type: application/json'
        ];

        if ($useAuth) {
            $headers[] = 'X-API-KEY: ' . $this->accessToken;
        }

        $ch = curl_init();

        curl_setopt($ch, CURLOPT_URL, $url);
        curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
        curl_setopt($ch, CURLOPT_CUSTOMREQUEST, $method);
        curl_setopt($ch, CURLOPT_HTTPHEADER, $headers);

        if ($body) {
            curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($body));
        }

        $response = curl_exec($ch);
        $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);

        if (curl_errno($ch)) {
            $error = curl_error($ch);
            curl_close($ch);
            throw new Exception('Erro de conexão com Pluggy: ' . $error);
        }

        curl_close($ch);

        $decoded = json_decode($response, true);

        if ($httpCode >= 400) {
            $message = $decoded['message'] ?? 'Erro desconhecido na Pluggy';
            throw new Exception($message);
        }

        return $decoded;
    }
}