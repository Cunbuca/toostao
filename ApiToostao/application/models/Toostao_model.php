<?php
defined('BASEPATH') or exit('Acesso proibido');

class Toostao_model extends CI_Model
{

    public function __construct()
    {
        parent::__construct();
        $this->load->database();
    }

    public function verify_users_existence($userName, $userEmail)
    {
        $this->db->from('users');
        $this->db->where('NomeDeUsuario', $userName);

        $queryName = $this->db->get();

        $this->db->from('users');
        $this->db->where('Email', $userEmail);

        $queryEmail = $this->db->get();

        if ($queryName->num_rows() === 0) {
            $nomeAvailable = true;
        } else {
            $nomeAvailable = false;
        }

        if ($queryEmail->num_rows() === 0) {
            $emailAvailable = true;
        } else {
            $emailAvailable = false;
        }

        return [$nomeAvailable, $emailAvailable];
    }

    public function cadastro_model($dadosUsuario)
    {
        $resultado = $this->db->insert('users', $dadosUsuario);
        return $resultado;
    }

    public function verify_user_creation($userName)
    {
        $this->db->from('users');
        $this->db->where('NomeDeUsuario', $userName);

        $queryName = $this->db->get();
        return $queryName;
    }
}
