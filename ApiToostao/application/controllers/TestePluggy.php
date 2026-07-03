<?php
class TestePluggy extends MY_Controller
{
    public function token()
    {
        $this->load->library('PluggyService');

        $this->pluggyservice->autenticar();

        // enquanto não tiver auth real:
        $userId = 123;

        $token = $this->pluggyservice->gerarConnectToken($userId);

        header('Content-Type: text/plain');

        echo trim($token);
        exit;
    }
}