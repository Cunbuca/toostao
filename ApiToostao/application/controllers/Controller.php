<?php
defined('BASEPATH') or exit('Acesso proibido!');

use PHPMailer\PHPMailer\PHPMailer;
use PHPMailer\PHPMailer\Exception;
use PHPMailer\PHPMailer\SMTP;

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
				'mensagem' => 'Dados invalidos'
			]);
			return;
		}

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

		$available = $this->Toostao_model->verify_users_existence($dados['usuario'], $dados['Email']);

		if (!$available[1]) {
			echo json_encode([
				'status' => false,
				'mensagem' => 'Email ja cadastrado',
			]);
			return;
		}

		if (!$available[0]) {
			echo json_encode([
				'status' => false,
				'mensagem' => 'Usuário ja cadastrado'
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
				'mensagem' => 'Dados invalidos'
			]);
			return;
		}

		$email = trim($dados['Email'] ?? ''); 	//valor do email aí
		$senha = $dados['Senha'] ?? ''; 		//valor da senha aí
		$ID    = $dados['ID']    ?? ''; 		//valor do IDlex aí
		$token = $dados['Token'] ?? ''; 		//valor do token aí


		if (!empty($token)) { //Se o token n tiver vazio, ele vai começar o processo de validação
			$tokenValido = $this->Toostao_model->DataToken($token, $ID); //Validação por meio da data de criação do token

			if ($tokenValido) { //Se o token for válido, ou seja, se a data de criação for menor que 2 dias
				echo json_encode([
					'status' => true,
					'mensagem' => 'Token Valido'
				]);
				//Vai direto pra homescreen, sem precisar fazer login
				return;

				//Se o token for inválido, ou seja, se a data de criação for maior que 2 dias, ele retorna a mensagem de token expirado
			} else {
				echo json_encode([
					'status' => false,
					'mensagem' => 'Token Invalido ou Expirado'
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

		$user  = $this->Toostao_model->buscar_usuario($email);

		if (!$user) {
			echo json_encode([
				'status' => false,
				'mensagem' => 'Senha ou email invalidos',
				'userInfo' => $user['senha']
			]);
			return;
		}

		if (!password_verify($senha, $user['senha'])) {
			echo json_encode([
				'status' => false,
				'mensagem' => 'Senha ou email invalidos'
			]);
			return;
		}
		$novoToken = bin2hex(random_bytes(16)); // Gera um novo token para o usuário

		$this->Toostao_model->SalvarToken($user['ID'], $novoToken); // Salva o novo token para o usuário


		echo json_encode([
			'status' => true,
			'mensagem' => 'Login realizado',
			'Token' => $novoToken,
			'usuario' => [
				'ID' => $user['ID'],
				'Nome' => $user['Nome'],
				'Email' => $user['Email']
			]
		]);
	}

	public function SendResetPassword()
	{
		require 'src/Exception.php';
		require 'src/PHPMailer.php';
		require 'src/SMTP.php';

		//1). Recebeu o pedido com o E-mail para enviar o codigo e que o usuario ja tem uma conta
		$json = file_get_contents('php://input');
		$dados = json_decode($json, true);

		if (!$dados) {
			echo json_encode([
				'status' => false,
				'mensagem' => 'Dados invalidos'
			]);
			return;
		}

		$email = $dados['Email'];

		//1.2). verifica se ja existe
		//procura no banco de dados
		$VerificarEmail = $this->Toostao_model->buscar_usuario($email);
		if ($VerificarEmail) {
			//2). Cria um codigo de identificação de 6 digitos
			$codigo = str_pad(random_int(0, 999999), 6, '0', STR_PAD_LEFT);

			$arrayCodigo = array(
				'CodigoSenha' => $codigo
			);

			$this->Toostao_model->SalvarCodigoPassword($arrayCodigo, $email);

			//3). Envia para o E-mail que o usuario informou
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
				$mail->Subject = 'Here is your verifcation code teste2';
				$mail->Body = "teste: Seu codigo de redefinição de senha e:<br>$codigo";
				$mail->AltBody = 'This is the body in plain text for non-HTML mail clients';

				$mail->send();

				echo json_encode([
					'status' => true,
					'mensagem' => 'Message has been sent',
					'codigo' => $codigo
				]);
				return;
			} catch (Exception $e) {
				echo "Message could not be sent. Mailer Error: {$mail->ErrorInfo}";
			}
		} else {
			echo json_encode([
				'status' => false,
				'mensagem' => 'este email não esta cadastrado, crie uma conta primeiro',
			]);
			return;
		}



		/*
		4). O usuario informa o codigo
		5). compara o codigo criado com o que o usuario retornou e se forem iguais o usuario realmente tem aquele email

		67). mais para frente adicionar um sistema que conecta com os aplicativos authenticadores
		*/
	}

	public function ReciveResetPassword()
	{
		$json = file_get_contents('php://input');
		$dados = json_decode($json, true);

		if (!$dados) {
			echo json_encode([
				'status' => false,
				'mensagem' => 'Dados invalidos'
			]);
			return;
		}

		$padrao = '/^(?=.*[a-zA-Z])(?=.*\d)(?=.*[!@#$%^&*(),.?":{}|<>_#\-+=§\[\]]).+$/';

		if (
			!preg_match($padrao, $dados["Senha"]) ||
			strlen($dados["Senha"]) < 12 ||
			strlen($dados["Senha"]) > 100
		) {
			echo json_encode([
				'status' => false,
				'mensagem' => 'Senha fraca'
			]);
			return;
		}

		$Senha = password_hash($dados["Senha"], PASSWORD_DEFAULT);
		$email = $dados["Email"];
		$codigoUser = $dados["Codigo"];

		$codigoDB = $this->Toostao_model->GetCodigoPassword($dados["Email"]);

		if ($codigoUser == $codigoDB) {

			$Senhaigual = $this->Toostao_model->buscar_usuario($email);

			if (!password_verify($dados["Senha"], $Senhaigual['senha'])) {
				$updatedPassword = $this->Toostao_model->updatePassword($Senha, $email);

				if ($updatedPassword) {
					echo json_encode([
						'status' => true,
						'mensagem' => 'senha trocada',
					]);
					return;
				} else {
					echo json_encode([
						'status' => false,
						'mensagem' => 'erro ao trocar a senha',
					]);
					return;
				}
				
			} else {
				echo json_encode([
					'status' => false,
					'mensagem' => 'senha igual a anterior',
					$Senhaigual['senha'],
					$dados["Senha"]
				]);
				return;
			}
		} else {
			echo json_encode([
				'status' => false,
				'mensagem' => 'codigo errado',
			]);
			return;
		}
	}
}
