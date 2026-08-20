<?php
defined('BASEPATH') or exit('Acesso proibido!');

require_once dirname(dirname(APPPATH)) . '/vendor/autoload.php';

$dotenv = Dotenv\Dotenv::createImmutable(dirname(dirname(APPPATH)));
$dotenv->load();

define('JWT_SECRET', $_ENV['JWT_SECRET']);

define(
    'PASSWORD_REQUIRED',
    '/^(?=.*[a-zA-Z])(?=.*\d)(?=.*[!@#$%^&*(),.?":{}|<>_#\-+=§\[\]]).+$/'
);

date_default_timezone_set('America/Sao_Paulo');

use PHPMailer\PHPMailer\PHPMailer;
use PHPMailer\PHPMailer\Exception;
use PHPMailer\PHPMailer\SMTP;
use Firebase\JWT\JWT;
use Firebase\JWT\Key;
use Firebase\JWT\ExpiredException;

require_once FCPATH . 'src/Exception.php';
require_once FCPATH . 'src/PHPMailer.php';
require_once FCPATH . 'src/SMTP.php';

header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, GET, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

/*
trocar todos os echo json_encode() pela função responder()
*/

class Controller extends CI_Controller
{
	public function __construct()
	{
		parent::__construct();
		$this->load->helper('url');
		$this->load->model('Toostao_model');
		$this->load->library('PluggyService');
	}

	public function cadastro()
	{
		$json = file_get_contents('php://input');
		$dados = json_decode($json, true);

		$dadosUsuario = [
			'Nome' => $dados['nome'],
			'NomeDeUsuario' => $dados['usuario'],
			'Email' => $dados['Email'],
			'Senha' => password_hash($dados["senha"], PASSWORD_DEFAULT)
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

		if (!$available[1]) {
			return $this->responder(false, 'Email ja cadastrado');
		}

		if (!$available[0]) {
			return $this->responder(false, 'Usuário ja cadastrado');
		}

		$this->Toostao_model->cadastro_model($dadosUsuario);

		$verify = $this->Toostao_model->verify_user_creation($dados['usuario']);

		if ($verify->num_rows() === 0) {
			return $this->responder(false, 'Erro ao criar usuário');
		}
		return $this->responder(true, 'Cadastro realizado');
	} /////  OK

	public function login()
	{
		$json = file_get_contents('php://input'); // Lendo os dados JSON da requisição
		$dados = json_decode($json, true); // Decodificando o JSON para um array associativo(os valores dos dados do usuário)

		$email = trim($dados['Email'] ?? ''); 	//valor do email aí
		$indice = ["Email" => $email];
		$senhaDigitada = $dados['Senha'] ?? ''; 		//valor da senha aí

		$payload = $this->validarToken();
		$user = [];

		if ($payload == NULL) {
			if (empty($email) || empty($senhaDigitada)) {
				return $this->responder(false, 'preencha os campos email e senha');
			}

			$invalido = 'Senha ou email invalidos';
			$user  = $this->Toostao_model->buscar_usuario($indice, "users");

			if (!$user || ($user['status'] ?? false) === false) {
    			return $this->responder(false, $invalido);
			}

			if (!password_verify($senhaDigitada, $user['senha'])) {
				return $this->responder(false, $invalido);
			}
		}
		if ($payload != NULL) {
			$payload = (array) $payload;
		}
		return $this->responder(true, 'Login realizado', [
			'Token' => $this->gerarToken($payload['sub'] ??  $user['ID']),
			'usuario' => $user['NomeDeUsuario'],
			'nome' => $user['Nome'],
			'email' => $user['Email'],
		]);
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
		if ($VerificarUser["status"]) {
			//2). Cria um codigo de identificação de 6 digitos
			$codigo = bin2hex(random_bytes(32));

			//0.1). Salva na tabela changePassword
			$arrayCodigo = array(
				'idUser' => $VerificarUser["ID"],
				'token' => hash('sha256', $codigo),
				'expirationDate'  => date('Y-m-d H:i:s', strtotime('+1 hour'))
			);

			$this->Toostao_model->SalvarCodigoPassword($arrayCodigo);

			$link = "http://localhost/toostao/ApiToostao/Controller/viewResetPassword?token={$codigo}";

			//3). Envia para o E-mail que o usuario informou
			$subject = "Here is your verifcation code teste2";
			$body = "teste: clique no link para redefinir sua senha:<br>" . $link;
			$altbody = 'This is the body in plain text for non-HTML mail clients';
			$email = $this->sendEmail($dados['Email'], $subject, $body, $altbody);
			if ($email) {
				return $this->responder(true, "verifique sua caixa de entrada ou ate o spam");
			}
		} else {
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
							$this->Toostao_model->updateIsValidCodigoPassword($Senhaigual["ID"]);
							return $this->responder(true, 'senha trocada');
						} else {
							return $this->responder(false, 'erro ao trocar a senha');
						}
					} else {
						return $this->responder(false, 'codigo invalido');
					}
				} else {
					return $this->responder(false, 'senha igual a anterior');
				}
			} else {
				return $this->responder(false, 'as senhas não batem');
			}
		} else {
			return $this->responder(false, 'codigo invalido');
		}
	} /////  OK falta enviar o email confirmando a troca

	private function responder(bool $status, string $mensagem, array $extra = [])
	{
		if (!$status) {
			http_response_code(400); // ou 422, como preferir
		}
		header('Content-Type: application/json');
		echo json_encode(array_merge([
			'status'   => $status,
			'mensagem' => $mensagem,
		], $extra));
	} /////  OK

	private function validarToken()
	{
    	$headers = getallheaders();
    	$authHeader = $headers['Authorization'] ?? $headers['authorization'] ?? null;

    	if (!$authHeader || stripos($authHeader, 'Bearer ') !== 0) {
        	return null;
    	}

    	$token = trim(substr($authHeader, 7));

    	try {
        	return JWT::decode($token, new Key(JWT_SECRET, 'HS256'));
    	} catch (ExpiredException $e) {
        	http_response_code(401);
        	$this->responder(false, "Token expirado");
        	exit;
    	} catch (\Exception $e) {
        	$this->responder(false, "Token invalido");
        	exit;
    	}
	}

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
		$mail = new PHPMailer(true);
		try {

			//Server settings
			$mail->isSMTP(); 									//Send using SMTP
			$mail->Host = 'smtp.gmail.com'; 					//Set the SMTP server to send through
			$mail->SMTPAuth = true; 							//Enable SMTP authentication
			$mail->Username = 'vinialfinito@gmail.com'; 		//SMTP username
			$mail->Password = 'qlgi novl lmvw tqui'; 			//SMTP password
			$mail->SMTPSecure = PHPMailer::ENCRYPTION_SMTPS; 	//Enable implicit TLS encryption
			$mail->Port = 465; 									//TCP port to connect to; use 587 if you have set `SMTPSecure = PHPMailer::ENCRYPTION_STARTTLS`

			//Recipients
			$mail->setFrom('vinialfinito@gmail.com');
			$mail->addAddress($email); //Name is optional

			//Content
			$mail->isHTML(true); //Set email format to HTML
			$mail->Subject = $subject;
			$mail->Body = $body;
			$mail->AltBody = $altbody;

			$mail->send();

			return true;
		} catch (Exception $e) {
			return $this->responder(false, "Message could not be sent. Mailer Error: {$mail->ErrorInfo}");
		}
	} /////  OK
}