<?php
defined('BASEPATH') or exit('Acesso proibido');

class Toostao_model extends CI_Model
{

    public function __construct()
    {
        parent::__construct();
        $this->load->database();
    }

    public function cadastro_model($dadosBanco)
    {
        $resultado = $this->db->insert('users', $dadosBanco);
        return $resultado;
    }
}