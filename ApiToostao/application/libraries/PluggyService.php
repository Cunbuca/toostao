<?php
defined('BASEPATH') OR exit('No direct script access allowed');

class PluggyService
{
    private $baseUrl;
    private $clientId;
    private $clientSecret;
    private $accessToken;

    public function __construct()
    {
        $this->baseUrl = 'https://api.pluggy.ai';

        // getenv() funciona mesmo quando $_ENV está vazio (variables_order = "GPCS")
        $this->clientId     = getenv('CLIENT_ID')     ?: ($_ENV['CLIENT_ID'] ?? null);
        $this->clientSecret = getenv('CLIENT_SECRET') ?: ($_ENV['CLIENT_SECRET'] ?? null);

        if (!$this->clientId || !$this->clientSecret) {
            throw new Exception('Pluggy credentials are not configured');
        }

        $this->accessToken = null;
    }

    /*
    |--------------------------------------------------------------------------
    | Pluggy authentication
    |--------------------------------------------------------------------------
    */
    public function authenticate()
    {
        $this->accessToken = $this->generateAccessToken();
    }

    private function generateAccessToken()
    {
        $response = $this->request('POST', '/auth', [
            'clientId'     => $this->clientId,
            'clientSecret' => $this->clientSecret
        ], false);

        if (!isset($response['apiKey'])) {
            throw new Exception('Failed to retrieve the Pluggy API key');
        }

        return $response['apiKey'];
    }

    /*
    |--------------------------------------------------------------------------
    | CONNECT TOKEN
    |--------------------------------------------------------------------------
    | O clientUserId PRECISA ir dentro de "options". Na raiz do body a Pluggy
    | responde 200, mas descarta o valor (o item fica com clientUserId nulo).
    */
    public function generateConnectToken($user_id)
    {
        $response = $this->request('POST', '/connect_token', [
            'options' => [
                'clientUserId' => (string) $user_id
            ]
        ]);

        if (!isset($response['accessToken'])) {
            throw new Exception('Failed to generate a connect token');
        }

        return $response['accessToken'];
    }

    /*
    |--------------------------------------------------------------------------
    | Connected items
    |--------------------------------------------------------------------------
    | ATENÇÃO: listar itens por clientUserId é opt-in por equipe na Pluggy.
    | O caminho confiável é salvar o itemId no seu banco quando o widget
    | terminar (onSuccess) e usar getItemById()/getAccounts($itemId).
    */
    public function getItems($user_id)
    {
        return $this->request('GET', '/v2/items?clientUserId=' . urlencode((string) $user_id));
    }

    public function getItemById($itemId)
    {
        return $this->request('GET', '/items/' . urlencode($itemId));
    }

    /*
    |--------------------------------------------------------------------------
    | ACCOUNTS
    |--------------------------------------------------------------------------
    */
    public function getAccounts($itemId)
    {
        return $this->request('GET', '/accounts?itemId=' . urlencode($itemId));
    }

    /*
    |--------------------------------------------------------------------------
    | TRANSACTIONS
    |--------------------------------------------------------------------------
    | $from e $to são opcionais, no formato YYYY-MM-DD (ex: 2026-10-01).
    | Sem filtro, vem só a primeira página (até 500 transações).
    */
    public function getTransactions($accountId, $dateFrom = null, $dateTo = null)
    {
        $query = '?accountId=' . urlencode($accountId);
        if ($dateFrom) {
            $query .= '&dateFrom=' . urlencode($dateFrom);
        }
        if ($dateTo) {
        $query .= '&dateTo=' . urlencode($dateTo);
        }

        $all = [];
        $maxPages = 20; // trava de segurança

    for ($i = 0; $i < $maxPages; $i++) {
        $page = $this->request('GET', '/v2/transactions' . $query);

        foreach (($page['results'] ?? []) as $transaction) {
            $all[] = $transaction;
        }

        $next = $page['next'] ?? null;
        if (!$next) {
            break;
        }

        // "next" é a query string pronta da próxima página
        $query = ($next[0] === '?') ? $next : '?' . ltrim($next, '&');
    }

    // mantém o formato que o controller já espera
    return ['results' => $all];
}

    /*
    |--------------------------------------------------------------------------
    | Core request
    |--------------------------------------------------------------------------
    */
    private function request($method, $endpoint, $body = null, $useAuth = true)
    {
        if ($useAuth && !$this->accessToken) {
            $this->authenticate();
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
        curl_setopt($ch, CURLOPT_TIMEOUT, 30);
        curl_setopt($ch, CURLOPT_CONNECTTIMEOUT, 10);

        if ($body !== null) {
            curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($body));
        }

        $response = curl_exec($ch);
        $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);

        if (curl_errno($ch)) {
            $error = curl_error($ch);
            curl_close($ch);
            throw new Exception('Connection error with Pluggy: ' . $error);
        }

        curl_close($ch);

        $decoded = json_decode($response, true);

        if ($httpCode >= 400) {
            if (function_exists('log_message')) {
                log_message('error', "Pluggy $method $endpoint -> HTTP $httpCode: $response");
            }
            $message = $decoded['message'] ?? 'Unknown Pluggy error';
            throw new Exception($message);
        }

        if ($decoded === null && json_last_error() !== JSON_ERROR_NONE) {
            if (function_exists('log_message')) {
                log_message('error', "Pluggy $method $endpoint returned invalid JSON: $response");
            }
            throw new Exception('Invalid response from Pluggy');
        }

        return $decoded;
    }
}