<?php
defined('BASEPATH') or exit('Acesso proibido!');

define('JWT_SECRET', $_ENV['JWT_SECRET']);
define('LINK_VALIDAR_EMAIL', $_ENV['LINK_VALIDAR_EMAIL']);
define('LINK_RESET_SENHA', $_ENV['LINK_RESET_SENHA']);
define('RESEND_MAIL_API_KEY', $_ENV['RESEND_MAIL_API_KEY']);
define('PASSWORD_REQUIRED', '/^(?=.*[a-zA-Z])(?=.*\d)(?=.*[!@#$%^&*(),.?":{}|<>_#\-+=§\[\]]).+$/');

date_default_timezone_set('America/Sao_Paulo');

use Firebase\JWT\JWT;
use Firebase\JWT\Key;
use Firebase\JWT\ExpiredException;

require 'vendor/autoload.php';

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
		$this->load->library('PluggyService');
	}

	////////////////////////////////////
	/*Public function*/
	////////////////////////////////////

	public function cadastro()
	{
		$json = file_get_contents('php://input');
		$dados = json_decode($json, true);

		if (empty($dados)) {
			return $this->responder(false, 'preencha todos os campos');
		}

		$codigo = bin2hex(random_bytes(32));
		$codigo = hash('sha256', $codigo);

		$dadosUsuario = [
			'Nome' => $dados['nome'],
			'NomeDeUsuario' => $dados['usuario'],
			'Email' => $dados['Email'],
			'Senha' => password_hash($dados["senha"], PASSWORD_DEFAULT),
			'StatusDaContaToken' => $codigo
		];

		if (
			(strlen($dados['nome']) < 2 || strlen($dados['nome']) > 100) ||
			(strlen($dados['usuario']) < 2 || strlen($dados['usuario']) > 20) ||
			(strlen($dados['Email']) < 2 || strlen($dados['Email']) > 100)
		) {
			return $this->responder(false, 'Nome, nome de usuário ou email inválidos');
		}

		if (
			!preg_match(PASSWORD_REQUIRED, $dados["senha"]) ||
			strlen($dados["senha"]) < 12 ||
			strlen($dados["senha"]) > 100
		) {
			return $this->responder(false, 'Senha fraca ou inválida');
		}

		$available = $this->Toostao_model->verify_users_existence($dados['usuario'], $dados['Email']);
		if ($available[1]) {
			return $this->responder(false, 'Email ja cadastrado');
		} else if ($available[0]) {
			return $this->responder(false, 'Usuário ja cadastrado');
		} else {
			$this->Toostao_model->cadastro_model($dadosUsuario);
			$verify = $this->Toostao_model->verify_user_creation($dados['usuario']);

			if ($verify->num_rows() === 0) {
				return $this->responder(false, 'Erro ao criar usuário');
			} else {
				$subject = "confirme o email";
				$body = "teste: clique no link para confirmar seu email:<br>" . LINK_VALIDAR_EMAIL . $codigo . "<br>caso não tenha sido voce não clique no link";
				$altbody = 'This is the body in plain text for non-HTML mail clients';
				$email = $this->sendEmail($dados['Email'], $subject, $body, $altbody);
				if ($email) {
					return $this->responder(true, "Cadastro realizado, verifique sua caixa de entrada ou ate o spam para confirmar o email");
				}
			}
		}
	} /////  OK

	public function login()
	{
		$json = file_get_contents('php://input'); // Lendo os dados JSON da requisição
		$dados = json_decode($json, true); // Decodificando o JSON para um array associativo(os valores dos dados do usuário)

		$email = trim($dados['Email'] ?? ''); 	//valor do email aí
		$senhaDigitada = $dados['Senha'] ?? ''; 		//valor da senha aí
		$invalido = 'Senha ou email invalidos';
		$validarToken = "";

		$headers = $_SERVER['HTTP_AUTHORIZATION'] ?? '';
		if ($headers != "") {

			// Formato esperado: "Bearer <token>"
			$token = str_replace('Bearer ', '', $headers);
			$validarToken = $this->validarToken($token);
			$indice = ["ID" => $validarToken['sub']];
			$user = $this->Toostao_model->buscar_usuario($indice, "users");
			$this->VerificarStatusDaConta($user["StatusDaConta"]);
			return $this->responder(true, 'Login realizado', ['NewToken' => $this->gerarToken($validarToken['sub'])]);
		} else {
			$userExistence = $this->Toostao_model->verify_users_existence(null, $dados['Email']);
			if ($userExistence[1]) {
				$indice = ["Email" => $email];
				$user = $this->Toostao_model->buscar_usuario($indice, "users");
				$this->VerificarStatusDaConta($user["StatusDaConta"]);
				if (empty($email) || empty($senhaDigitada)) {
					return $this->responder(false, 'preencha os campos email e senha');
				}

				if (!$user) {
					return $this->responder(false, $invalido);
				}

				if (!password_verify($senhaDigitada, $user['senha'])) {
					return $this->responder(false, $invalido);
				}
				return $this->responder(true, 'Login realizado', ['NewToken' => $this->gerarToken($user['ID'])]);
			} else {
				return $this->responder(false, $invalido);
			}
		}
	} /////  OK

	public function esqueciSenha()
	{
		//1). Recebeu o pedido com o E-mail para enviar o codigo e que o usuario ja tem uma conta
		$json = file_get_contents('php://input');
		$dados = json_decode($json, true);

		if (!$dados) {
			return $this->responder(false, 'preencha os campos corretamente');
		}

		$emailQuery = ["Email" => $dados['Email']];

		//1.2). verifica se ja existe
		//procura no banco de dados
		$VerificarUser = $this->Toostao_model->buscar_usuario($emailQuery, "users");
		$this->VerificarStatusDaConta($VerificarUser["StatusDaConta"]);
		//2). Cria um codigo de identificação de 6 digitos
		$codigo = bin2hex(random_bytes(32));

		//0.1). Salva na tabela changePassword
		$arrayCodigo = array(
			'idUser' => $VerificarUser["ID"],
			'token' => hash('sha256', $codigo),
			'expirationDate'  => date('Y-m-d H:i:s', strtotime('+1 hour'))
		);

		$this->Toostao_model->SalvarCodigo($arrayCodigo, 'changepassword');

		$link = LINK_RESET_SENHA . $codigo;

		//3). Envia para o E-mail que o usuario informou
		$subject = "Here is your verifcation code teste2";
		$body = "teste: clique no link para redefinir sua senha:<br>" . $link;
		$altbody = 'This is the body in plain text for non-HTML mail clients';
		$email = $this->sendEmail($dados['Email'], $subject, $body, $altbody);
		if ($email) {
			return $this->responder(true, "verifique sua caixa de entrada ou ate o spam");
		}
		/*
		4). O usuario informa o codigo
		5). compara o codigo criado com o que o usuario retornou e se forem iguais o usuario realmente tem aquele email

		67). mais para frente adicionar um sistema que conecta com os aplicativos authenticadores
		*/
	} /////  OK 
	/*
		Vulnerabilidade: e possivel saber quais 
		Emails estão cadastrados analizando o 
		tempo que ele demora para dar a 
		resposta de que o email foi enviado
		se demorar mais de 1000ms e porque 
		tentou enviar para um email que esta 
		cadastrado por mais que esse email não 
		exista de verdade e se demorar em torno 
		de uns 30 150ms para responder e porque 
		não existe esse email cadastrado no 
		sistema.??SERA??
	*/
	public function viewResetPassword()
	{
		$token = $this->input->get('token');
		if (empty($token)) {
			exit;
		}
		$userId = $this->Toostao_model->getUserIdByTokenHash(hash('sha256', $token));
		if ($userId) {
			return $this->load->view('resetPassword_view', ['token' => $token, 'userId' => $userId]);
		}
		return $this->load->view('erroResetPassword_view');
	} /////  OK 

	public function ResetPassword()
	{
		$json = file_get_contents('php://input');
		$dados = json_decode($json, true);
		//bobinobis
		if (
			!preg_match(PASSWORD_REQUIRED, $dados["Senha"]) ||
			strlen($dados["Senha"]) < 12 ||
			strlen($dados["Senha"]) > 100
		) {
			return $this->responder(false, 'senha fraca');
		}

		$Senha = password_hash($dados["Senha"], PASSWORD_DEFAULT);
		$userId = ["ID" => $dados["userId"]];
		$codigoUser = $dados["token"];

		$Senhaigual = $this->Toostao_model->buscar_usuario($userId, "users");
		$this->VerificarStatusDaConta($Senhaigual["StatusDaConta"]);

		$codigoDB = $this->Toostao_model->GetCodigoPassword($Senhaigual["ID"]);
		$codigohash = hash('sha256', $codigoUser);

		if (hash_equals($codigoDB, $codigohash)) {
			if ($dados["Senha"] == $dados["Senha2"]) {
				if (!password_verify($dados["Senha"], $Senhaigual['senha'])) {
					$isValid = (array) $this->Toostao_model->verifyIsValidCodigoPassword($Senhaigual["ID"]);
					if ($isValid["isValid"] == 1) {
						$updatePassword = $this->Toostao_model->updatePassword($Senha, $Senhaigual["Email"]);
						if ($updatePassword) {
							$subject = "sobre a sua conta no toostão ltda";
							$body = "<h1>senha redefinida com sucesso</h1>";
							$altbody = 'senha redefinida com sucesso';
							$this->sendEmail($Senhaigual["Email"], $subject, $body, $altbody);
							$where = array('idUser', $Senhaigual["ID"]);
							$update = array('isValid' => 0);
							$this->Toostao_model->updateStatus($where, $update, 'changepassword');
							return $this->responder(true, 'senha trocada');
						} else {
							return $this->responder(false, 'erro ao trocar a senha');
						}
					} else {
						return $this->responder(false, 'Tempo expirado');
					}
				} else {
					return $this->responder(false, 'senha igual a anterior');
				}
			} else {
				return $this->responder(false, 'as senhas não batem');
			}
		} else {
			return $this->responder(false, 'Tempo expirado');
		}
	} /////  OK

	public function ValidarEmail()
	{
		$json = file_get_contents('php://input');
		$dados = json_decode($json, true);

		$indice = ["StatusDaContaToken" => $dados['token']];

		$user = $this->Toostao_model->buscar_usuario($indice, "users");

		$where = array('ID', $user["ID"]);
		$update = array('StatusDaConta' => "1");

		if ($user == false) {
			$this->responder(false, "codigo invalido");
		} else {
			$this->Toostao_model->updateStatus($where, $update, "users");
			$subject = "seu email foi verificado";
			$body = "seu email foi verificado com sucesso";
			$altbody = 'This is the body in plain text for non-HTML mail clients';

			$this->sendEmail($user['Email'], $subject, $body, $altbody);
			return $this->responder(true, "conta verificada");
		}
	}

	public function viewValidarEmail()
	{
		$token = $this->input->get('token');
		if (empty($token)) {
			exit;
		}
		return $this->load->view('ValidarEmail_view', ['token' => $token]);
	}

	////////////////////////////////////
	/*Private function*/
	////////////////////////////////////

	private function responder(bool $status, string $mensagem, array $extra = [])
	{
		if (!$status) {
			http_response_code(400);
		}
		//Ropopinpim. Author: Kennedy Roberto
		header('Content-Type: application/json');
		echo json_encode(array_merge([
			'status'   => $status,
			'mensagem' => $mensagem,
		], $extra));
	} /////  OK

	private function validarToken(String $token)
	{
		try {
			$decoded = (array) JWT::decode($token, new Key(JWT_SECRET, 'HS256'));
			return $decoded;
		} catch (ExpiredException $e) {
			http_response_code(401);
			$this->responder(false, "Token expirado");
			exit;
		} catch (\Exception $e) {
			$this->responder(false, "Token invalido");
			exit;
		}
	} /////  OK

	private function gerarToken(String $userID)
	{
		$issuedAt = time();
		$expira = $issuedAt + (60 * (60 * (2 * 24))); // 2 dias

		$payload = [
			'iss' => 'toostao.com.br', 	// emissor
			'iat' => $issuedAt,       	// criado em
			'exp' => $expira,          	// expira em
			'sub' => $userID,      		// id do usuário
		];

		$novoToken = JWT::encode($payload, JWT_SECRET, 'HS256');

		return $novoToken;
	} /////  OK

	private function sendEmail(String $email, String $subject, String $body, String $altbody)
	{
		$resend = Resend::client(RESEND_MAIL_API_KEY);
		try {
			$result = $resend->emails->send([
				'from' => 'onboarding@resend.dev',
				'to' => 'vinialfinito@gmail.com'/*$email*/,
				'subject' => $subject,
				'html' => $body,
				'text' => $altbody
			]);
			return [true, $result];
		} catch (Exception $e) {
			$erro = [htmlspecialchars($e->getMessage())];
			return $this->responder(false, "Nao foi possivel enviar o email", $erro);
		}
	}

	private function VerificarStatusDaConta(String $StatusDaConta)
	{
		if ($StatusDaConta == 0) {
			$this->responder(false, "email ainda nao verificado");
			exit;
		} else {
			return true;
		}
	}
}
