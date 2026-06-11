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
    public function buscar_usuario($email)
    {
        $query = $this->db->get_where(
            'users',
            array('Email' => $email)
        );

        if (!$query->row()) {
            return false;
        }

        return $query->row();
    }
    public function DataToken($token)
    {
        // Aqui ele faz a consulta na tabela de registroslogin para verificar a data de criação do token
        $this->db->select('TokenDataEntry');
        $this->db->from('registroslogin');
        $this->db->where('Token', $token);
        $this->db->where('TokenDataEntry >=', 'NOW() - INTERVAL 2 DAY', false);// Ele verifica se a data de criação do token é maior que 2 dias, ou seja, se o token é válido ou não
        $query = $this->db->get();
        return ($query->num_rows() > 0);
    }
    public function SalvarToken($userId, $token)
    {
        $dados = array(
            'Token' => $token,
            'TokenDataEntry' => date('Y-m-d H:i:s')
        );

        // 1️⃣ Verifica se já existe alguma linha para esse userID na tabela
        $this->db->where('userID', $userId);
        $query = $this->db->get('registroslogin');

        if ($query->num_rows() > 0) {
            // 2️⃣ Se já existe, atualiza (UPDATE) a linha antiga com o novo token e nova data
            $this->db->where('userID', $userId);
            return $this->db->update('registroslogin', $dados);
        } else {
            // 3️⃣ Se não existe nada (primeiro login da vida), aí sim faz o INSERT
            $dados['userID'] = $userId;
            return $this->db->insert('registroslogin', $dados);
        }
    }
}