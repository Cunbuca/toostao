<?php
defined('BASEPATH') or exit('Access denied');

class Toostao_model extends CI_Model
{
    public function __construct()
    {
        parent::__construct();
        $this->load->database();
    }

    public function areUserCredentialsAvailable(?string $username, string $email): array
    {
        $usernameAvailable = true;
        if ($username !== null) {
            $this->db->from('users');
            $this->db->where('username', $username);
            $usernameAvailable = $this->db->get()->num_rows() === 0;
        }

        $this->db->from('users');
        $this->db->where('email', $email);
        $emailAvailable = $this->db->get()->num_rows() === 0;

        return [$usernameAvailable, $emailAvailable];
    }

    public function createUser(array $userData): bool
    {
        return $this->db->insert('users', $userData);
    }

    public function findUserByUsername(string $username)
    {
        $this->db->from('users');
        $this->db->where('username', $username);

        return $this->db->get();
    }

    public function findUser(array $criteria, string $table): array
    {
        $this->db->where($criteria);
        $this->db->limit(1);
        $query = $this->db->get($table);
        $record = $query->row();
        if (!$record) {
            return [
                'success' => false,
                'error' => $this->db->error()['message']
            ];
        }

        $record = (array) $record;

        return [
            'success' => true,
            'password_hash' => $record['password_hash'] ?? $record['Senha'] ?? null,
            'id' => $record['id'] ?? $record['ID'] ?? null,
            'name' => $record['name'] ?? $record['Nome'] ?? null,
            'username' => $record['username'] ?? $record['Usuario'] ?? null,
            'email' => $record['email'] ?? $record['Email'] ?? null,
            'account_status' => $record['account_status'] ?? 1
        ];
    }

    public function updateToken(array $tokenData, string $table, array $criteria): void
    {
        $this->db->where($criteria);
        $this->db->update($table, $tokenData);
    }

    public function saveToken(array $tokenData, string $table): void
    {
        $this->db->insert($table, $tokenData);
    }

    public function getPasswordResetToken(int $userId): ?string
    {
        $record = $this->db
            ->select('token')
            ->from('password_reset_tokens')
            ->where('user_id', $userId)
            ->order_by('id', 'DESC')
            ->limit(1)
            ->get()
            ->row();

        return $record ? $record->token : null;
    }

    public function updatePassword(string $passwordHash, string $email): bool
    {
        $this->db->set('password_hash', $passwordHash);
        $this->db->where('email', $email);
        $this->db->update('users');

        return $this->db->affected_rows() > 0;
    }

    public function updateLatestStatus(array $criteria, array $updates, string $table): void
    {
        $this->db->where($criteria[0], $criteria[1]);
        $this->db->order_by($criteria[0], 'DESC');
        $this->db->limit(1);
        $this->db->update($table, $updates);
    }

    public function updateLatestStatusById(array $criteria, array $updates, string $table): void
    {
        $this->db->where($criteria[0], $criteria[1]);
        $this->db->order_by('id', 'DESC');
        $this->db->limit(1);
        $this->db->update($table, $updates);
    }

    public function isLatestTokenValid(int $userId, string $table): array
    {
        $record = $this->db
            ->select('is_valid')
            ->from($table)
            ->where('user_id', $userId)
            ->order_by('id', 'DESC')
            ->limit(1)
            ->get()
            ->row();

        return (array) $record;
    }

    public function getUserIdByTokenHash(string $tokenHash, string $table)
    {
        $record = $this->db
            ->select('user_id')
            ->select('is_valid')
            ->from($table)
            ->where('token', $tokenHash)
            ->limit(1)
            ->get()
            ->row();

        if ($record) {
            if ($record->is_valid != 1) {
                return false;
            }

            return $record->user_id;
        }

        return false;
    }

    public function deleteExpiredAccounts(): array
    {
        $query = $this->db
            ->select('user_id')
            ->from('account_deletion_tokens')
            ->where('is_valid', 1)
            ->where('expiration_date<=', 'CURDATE()', false)
            ->get();
        $records = $query->result_array();
        $deletedUserIds = [];

        foreach ($records as $record) {
            $this->db
                ->where('id', $record['user_id'])
                ->delete('users');
            $deletedUserIds[] = $record['user_id'];
        }

        return [
            'deleted_user_ids' => $deletedUserIds,
            'count' => count($deletedUserIds)
        ];
    }


    /**
     * Salva uma conexão Pluggy vinculada ao usuário autenticado.
    * Compatível com a tabela pluggy_connections do esquema atual.
     */
    public function salvarItemPluggy($userId, $itemId)
    {
        $existente = $this->db
            ->where('user_id', $userId)
            ->where('item_id', $itemId)
            ->get('pluggy_connections')
            ->row();

        if ($existente) {
            return true;
        }

        return $this->db->insert('pluggy_connections', [
            'user_id' => $userId,
            'item_id' => $itemId
        ]);
    }

    public function savePluggyConnection(array $connectionData): bool
    {
        return $this->db->insert('pluggy_connections', $connectionData);
    }
}
