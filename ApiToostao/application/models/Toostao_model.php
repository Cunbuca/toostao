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

    public function buscar_usuario(array $indice, string $tabela)
    {
        $this->db->where($indice);
        $this->db->limit(1);
        $query = $this->db->get($tabela);

        if (!$query->row()) {
            return [
                'status' => false,
            ];
        } else {
            return [
                'status' => true,
                'senha' => $query->row()->Senha,
                'ID' => $query->row()->ID,
                'Nome' => $query->row()->Nome,
                'Email' => $query->row()->Email
            ];
        }
    } /////  OK

    public function SalvarCodigoPassword($codigo)
    {
        $this->db->insert('changepassword', $codigo);
    } /////  OK

    public function GetCodigoPassword($ID)
    {
        $this->db->select('token, expirationDate');
        $this->db->from('changepassword');
        $this->db->where('idUser', $ID);
        $this->db->order_by('ID', 'DESC');
        $this->db->limit(1);

        return $this->db->get()->row();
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

    public function updateIsValidCodigoPassword(string $idUser)
    {
        $this->db->where('idUser', $idUser);
        $this->db->order_by('id', 'DESC');
        $this->db->limit(1);
        $this->db->update('changepassword', [
            'isValid' => 0
        ]);
    } /////  OK

    public function verifyIsValidCodigoPassword(string $idUser)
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

    public function getUserIdByTokenHash(string $tokenHash)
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
        }
        return $registro["idUser"];
    }

    public function salvarItemPluggy($userId, $itemId)
    {
        // evita duplicar se o mesmo item já estiver salvo pra esse usuário
        $this->db->where('user_id', $userId);
        $this->db->where('item_id', $itemId);
        $existente = $this->db->get('conexoes_pluggy')->row();

        if ($existente) {
            $this->db->where('id', $existente->id);
            return $this->db->update('conexoes_pluggy', [
                'updated_at' => date('Y-m-d H:i:s')
            ]);
        }

        // banco novo pra esse usuário: insere uma linha nova (não sobrescreve as outras)
        return $this->db->insert('conexoes_pluggy', [
            'user_id' => $userId,
            'item_id' => $itemId
        ]);
    }
}
