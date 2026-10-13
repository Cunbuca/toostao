<?php
defined('BASEPATH') OR exit('No direct script access allowed');

define('CLIENT_SECRET', $_ENV['CLIENT_SECRET']);
define('CLIENT_ID', $_ENV['CLIENT_ID']);

class PluggyService
{
    private $baseUrl;
    private $clientId;
    private $clientSecret;
    private $accessToken;

    public function __construct()
    {
        $this->baseUrl = 'https://api.pluggy.ai';

        $this->clientId = CLIENT_ID;
        $this->clientSecret = CLIENT_SECRET;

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
            'clientId' => $this->clientId,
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
    */

    public function generateConnectToken($user_id)
    {
        $response = $this->request('POST', '/connect_token', [
            'clientUserId' => $user_id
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
    */

    public function getItems($user_id)
    {
        return $this->request('GET', '/items?clientUserId=' . $user_id);
    }

    public function getItemById($itemId)
    {
        return $this->request('GET', '/items/' . $itemId);
    }

    /*
    |--------------------------------------------------------------------------
    | ACCOUNTS
    |--------------------------------------------------------------------------
    */

    public function getAccounts($itemId)
    {
        return $this->request('GET', '/accounts?itemId=' . $itemId);
    }

    /*
    |--------------------------------------------------------------------------
    | TRANSACTIONS
    |--------------------------------------------------------------------------
    */

    public function getTransactions($accountId)
    {
        return $this->request('GET', '/transactions?accountId=' . urlencode($accountId) . '&pageSize=500');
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

        if ($body) {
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
            $message = $decoded['message'] ?? 'Unknown Pluggy error';
            throw new Exception($message);
        }

        return $decoded;
    }
}