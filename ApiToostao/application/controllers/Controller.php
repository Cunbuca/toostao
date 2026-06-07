<?php
defined('BASEPATH') or exit('Acesso proibido!');

header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, GET, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

class Controller extends CI_Controller
{
	public function __construct()
	{
		parent::__construct();
		$this->load->helper('url');
		$this->load->model('Toostao_model');
	}

	public function cadastro()
	{
		$status = false;
		$resposta = "";

		$json = file_get_contents('php://input');
		$dados = json_decode($json, true);

		$dadosUsuario = [
			'Nome'  => $dados['nome'],
			'NomeDeUsuario' => $dados['usuario'],
			'Email' => $dados['email'],
			'Senha' => password_hash($dados["senha"], PASSWORD_DEFAULT)
		];

		if ((strlen($dados['nome']) > 1 && strlen($dados['nome']) < 100) &&
			(strlen($dados['usuario']) > 1 && strlen($dados['usuario']) < 20) &&
			(strlen($dados['email']) > 1 && strlen($dados['email']) < 100)
		) {

			$padrao = '/^(?=.*[a-zA-Z])(?=.*\d)(?=.*[!@#$%^&*(),.?":{}|<>_#\-+=§\[\]]).+$/';
			
			if (preg_match($padrao, $dados["senha"]) && strlen($dados["senha"]) > 12 && strlen($dados["senha"]) < 100) {

				$available = $this->Toostao_model->verify_users_existence($dados['usuario'], $dados['email']);

				if ($available[1]) {
				} else {

					$resposta = "Usuario ja cadastrado com esse Email ";
					$status = false;

				}

				if ($available[0]) {
				} else {

					$resposta = $resposta . "Usuario ja cadastrado com esse UserName";
					$status = false;

				}

				if (!($available[0] && $available[1])) {

				} else {

					$this->Toostao_model->cadastro_model($dadosUsuario);

					$verify = $this->Toostao_model->verify_user_creation($dados['usuario']);

					if ($verify->num_rows() === 0) {

						$resposta = "Cadastro não Realizado Erro Encontrado";
						$status = false;

					} else {

						$resposta = "Cadastro Realizado";
						$status = true;

					}
				}
			} else {

				$resposta = "A senha deve conter ao menos 12 caracteres um numero uma letra e um caracter especial";
				$status = false;

			}

		} else {

			$resposta = "Nome de usuario, nome e e-mail muito grande ou muito pequeno";
			$status = false;

		}

		echo json_encode([
			'status' => $status,
			'mensagem' => $resposta,
		]);

	}

	public function login()
	{
		$status = false;
		$resposta = "";

		$json = file_get_contents('php://input');
		$dados = json_decode($json, true);

		if (!$dados) {
			$status = false;
			$resposta = "Dados inválidos";
		} else {

			$email = trim($dados['email'] ?? '');
			$senha = $dados['senha'] ?? '';

			if (empty($email) || empty($senha)) {
				$status = false;
				$resposta = "Email e senha sao obrigatorios";
			} else {

				$query = $this->db
					->where('Email', $email)
					->get('users');
				
				$results = $query->result();

				if ($query->num_rows() === 1 && password_verify($senha, $results[0]->Senha)) {
					$status = true;
					$resposta = "Login realizado";
				} else {
					$status = false;
					$resposta = "Senha ou email invalidos";
				}
			}
		}

		echo json_encode([
			'status' => $status,
			'message' => $resposta,
		]);
	}
}
