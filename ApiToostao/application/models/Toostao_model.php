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
        $nomeAvailable = 0;
        if ($userName != null) {
            $this->db->from('users');
            $this->db->where('NomeDeUsuario', $userName);

            $queryName = $this->db->get();

            if ($queryName->num_rows() === 0) {
                $nomeAvailable = false;
            } else {
                $nomeAvailable = true;
            }
        }

        $this->db->from('users');
        $this->db->where('Email', $userEmail);

        $queryEmail = $this->db->get();

        if ($queryEmail->num_rows() === 0) {
            $emailAvailable = false;
        } else {
            $emailAvailable = true;
        }

        return [$nomeAvailable, $emailAvailable];
    } /////  OK

    public function cadastro_model($dadosUsuario)
    {
        $resultado = $this->db->insert('users', $dadosUsuario);
        return $resultado;
    } /////  OK

    public function verify_user_creation($userName)
    {
        $this->db->from('users');
        $this->db->where('NomeDeUsuario', $userName);

        $queryName = $this->db->get();
        return $queryName;
    } /////  OK

    public function buscar_usuario(array $indice, String $tabela)
    {
        $this->db->where($indice);
        $this->db->limit(1);
        $query = $this->db->get($tabela);
        if (!$query->row()) {
            return [
                'status' => false,
                "erro" => $query->err
            ];
        } else {
            return [
                'status' => true,
                'senha' => $query->row()->Senha,
                'ID' => $query->row()->ID,
                'Nome' => $query->row()->Nome,
                'Email' => $query->row()->Email,
                'StatusDaConta' => $query->row()->StatusDaConta
            ];
        }
    } /////  OK

    public function AdicionarCodigo(array $codigo, String $table, array $se)
    {
        $this->db->where($se);
        $this->db->update($table, $codigo);
    } /////  OK

    public function SalvarCodigo(array $codigo, String $table)
    {
        $this->db->insert($table, $codigo);
    } /////  OK

    public function GetCodigoPassword($ID)
    {
        $this->db->select('token');
        $this->db->from('changepassword');
        $this->db->where('idUser', $ID);
        $this->db->order_by('ID', 'DESC');
        $this->db->limit(1);

        $codigoDB = $this->db->get()->row()->token;
        return $codigoDB;
    } /////  OK

    public function updatePassword($Senha, $email)
    {
        $this->db->set('Senha', $Senha);
        $this->db->where('Email', $email);
        $this->db->update('users');

        if (!$this->db->affected_rows() > 0) {
            return false;
        } else {
            return true;
        }
    } /////  OK

    public function updateStatus(array $where, array $update, string $tabela)
    {
        $this->db->where($where[0], $where[1]);
        $this->db->order_by($where[0], 'DESC');
        $this->db->limit(1);
        $this->db->update($tabela, $update);
    } /////  OK

    public function updateStatusUser($Senha, $email)
    {
        $this->db->where($where);
        $this->db->limit(1);
        $this->db->update($tabela, $update);

        if (!$this->db->affected_rows() > 0) {
            return false;
        } else {
            return true;
        }
    } /////  OK

    public function verifyIsValidCodigoPassword(String $idUser)
    {
        $registro = $this->db
            ->select('isValid')
            ->from('changepassword')
            ->where('idUser', $idUser)
            ->order_by('id', 'DESC')
            ->limit(1)
            ->get()
            ->row();
        return $registro;
    } /////  OK

    public function getUserIdByTokenHash(String $tokenHash)
    {
        $registro = (array) $this->db
            ->select('isValid')
            ->select('idUser', 'isValid')
            ->from('changepassword')
            ->where('token', $tokenHash)
            ->limit(1)
            ->get()
            ->row();
        if ($registro["isValid"] == 0) {
            return false;
        } else {
            return $registro["idUser"];
        }
    }

    public function SalvarItemPluggy(array $dados)
    {
        return $this->db->insert('conexoes_pluggy', $dados);
    }
}
