<?php
class PluggyAuthService
{
    private $clientId;
    private $clientSecret;
    private $baseUrl = 'https://api.pluggy.ai';

    public function __construct()
    {
        $this->clientId = $_ENV['CLIENT_ID'] ?? '';
        $this->clientSecret = $_ENV['CLIENT_SECRET'] ?? '';
    }
    public function getApiKey()
    {
        $context = stream_context_create([
            'http' => [
                'method' => 'POST',
                'header' => "Content-Type: application/json\r\n",
                'content' => json_encode([
                    'clientId' => $this->clientId,
                    'clientSecret' => $this->clientSecret
                ]),
                'ignore_errors' => true
            ]
        ]);

        $authResponse = file_get_contents(
            $this->baseUrl . '/auth',
            false,
            $context
        );

        $data = json_decode($authResponse, true);

        return $data['apiKey'];
    }

}


?>