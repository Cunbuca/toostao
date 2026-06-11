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
		$json = file_get_contents('php://input');
		$dados = json_decode($json, true);

		if (!$dados) {
			echo json_encode([
				'status' => false,
				'mensagem' => 'Dados inválidos'
			]);
			return;
		}

		$dadosUsuario = [
			'Nome' => $dados['nome'],
			'NomeDeUsuario' => $dados['usuario'],
			'Email' => $dados['email'],
			'Senha' => password_hash($dados["senha"], PASSWORD_DEFAULT)
		];

		if (
			(strlen($dados['nome']) < 2 || strlen($dados['nome']) > 100) ||
			(strlen($dados['usuario']) < 2 || strlen($dados['usuario']) > 20) ||
			(strlen($dados['email']) < 2 || strlen($dados['email']) > 100)
		) {
			echo json_encode([
				'status' => false,
				'mensagem' => 'Nome, usuário ou email inválidos'
			]);
			return;
		}

		$padrao = '/^(?=.*[a-zA-Z])(?=.*\d)(?=.*[!@#$%^&*(),.?":{}|<>_#\-+=§\[\]]).+$/';

		if (
			!preg_match($padrao, $dados["senha"]) ||
			strlen($dados["senha"]) < 12 ||
			strlen($dados["senha"]) > 100
		) {
			echo json_encode([
				'status' => false,
				'mensagem' => 'Senha fraca ou inválida'
			]);
			return;
		}

		$available = $this->Toostao_model->verify_users_existence($dados['usuario'], $dados['email']);

		if (!$available[1]) {
			echo json_encode([
				'status' => false,
				'mensagem' => 'Email já cadastrado'
			]);
			return;
		}

		if (!$available[0]) {
			echo json_encode([
				'status' => false,
				'mensagem' => 'Usuário já cadastrado'
			]);
			return;
		}

		$this->Toostao_model->cadastro_model($dadosUsuario);

		$verify = $this->Toostao_model->verify_user_creation($dados['usuario']);

		if ($verify->num_rows() === 0) {
			echo json_encode([
				'status' => false,
				'mensagem' => 'Erro ao criar usuário'
			]);
			return;
		}

		echo json_encode([
			'status' => true,
			'mensagem' => 'Cadastro realizado'
		]);
	}
	public function validar_Token($userId)
	{
		$token = bin2hex(random_bytes(16));
		$tokenData = array(
			'Token' => $token,
			'TokenDataEntry' => date('Y-m-d H:i:s')
		);

		$this->db->where('userID', $userId);
		$this->db->update('registroslogin', $tokenData);

		echo json_encode([
			'status' => true,
			'Token' => $token
		]);

		return $token;
	}


	public function login()
	{
		// Lendo os dados JSON da requisição
		$json = file_get_contents('php://input');
		// Decodificando o JSON para um array associativo(os valores dos dados do usuário)
		$dados = json_decode($json, true);


		//se o json for inválido, ou seja, se os dados do usuário não forem recebidos corretamente, ele retorna a mensagem de dados inválidos
		if (!$dados) {
			echo json_encode([
				'status' => false,
				'mensagem' => 'Dados inválidos'
			]);
			return;
		}

		$email = trim($dados['Email'] ?? ''); //valor do email aí
		$senha = $dados['Senha'] ?? '';//valor da senha aí
		$token = $dados['Token'] ?? '';//valor do token aí


		if (!empty($token)) { //Se o token n tiver vazio, ele vai começar o processo de validação
			$tokenValido = $this->Toostao_model->DataToken($token);//Validação por meio da data de criação do token

			if ($tokenValido) { //Se o token for válido, ou seja, se a data de criação for menor que 2 dias
				echo json_encode([
					'status' => true,
					'mensagem' => 'Token Válido'
				]);
				//Vai direto pra homescreen, sem precisar fazer login
				return;

				//Se o token for inválido, ou seja, se a data de criação for maior que 2 dias, ele retorna a mensagem de token expirado
			} else {
				echo json_encode([
					'status' => false,
					'mensagem' => 'Token Expirado'
				]);
				return;
			}
		}
		if (empty($email) || empty($senha)) {
			echo json_encode([
				'status' => false,
				'mensagem' => 'Email e senha são obrigatórios'
			]);
			return;
		}

		$user = $this->Toostao_model->buscar_usuario($email);

		if (!$user) {
			echo json_encode([
				'status' => false,
				'mensagem' => 'Senha ou email inválidos'
			]);
			return;
		}

		if (!password_verify($senha, $user->Senha)) {
			echo json_encode([
				'status' => false,
				'mensagem' => 'Senha ou email inválidos'
			]);
			return;
		}
		$novoToken = bin2hex(random_bytes(16)); // Gera um novo token para o usuário

		$this->Toostao_model->SalvarToken($user->ID, $novoToken); // Salva o novo token para o usuário


		echo json_encode([
			'status' => true,
			'mensagem' => 'Login realizado',
			'Token' => $novoToken,
			'usuario' => [
				'ID' => $user->ID,
				'Nome' => $user->Nome,
				'Email' => $user->Email
			]
		]);
	}
}
