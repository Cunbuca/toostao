<?php
class PluggyAuthService
{
    private $clientId;
    private $clientSecret;
    private $baseUrl = 'https://api.pluggy.ai';

    public function __construct()
    {
        $this->clientId = '82a37baf-a82a-4818-903e-2799128e72e7';
        $this->clientSecret = '0IsQsASkuqRI-Gs4eDHlvb6EP6oSiZlDlv3eig3e0UQ';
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