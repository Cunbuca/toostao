<?php
defined('BASEPATH') or exit('Acesso proibido');

class Toostao_model extends CI_Model
{

    public function __construct()
    {
        parent::__construct();
        // A biblioteca 'database' deve estar no autoload!
        // $this->load->database();
    }

    public function inserir($dados)
    {
        // INSERT INTO pessoas VALUES (...)
        return $this->db->insert('pessoas', $dados);
    }
}
