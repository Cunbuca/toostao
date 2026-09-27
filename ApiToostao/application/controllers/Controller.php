<?php
defined('BASEPATH') or exit('Acesso proibido!');

define('JWT_SECRET', $_ENV['JWT_SECRET']);
define('LINK_VALIDAR_EMAIL', $_ENV['LINK_VALIDAR_EMAIL']);
define('LINK_RESET_SENHA', $_ENV['LINK_RESET_SENHA']);
define('RESEND_MAIL_API_KEY', $_ENV['RESEND_MAIL_API_KEY']);
define('PRODUCTION_EMAIL', $_ENV['PRODUCTION_EMAIL']);
define('DEVELOPMENT_EMAIL', $_ENV['DEVELOPMENT_EMAIL']);
define('LINK_SOFTDELETE', $_ENV['LINK_SOFTDELETE']);
define('PASSWORD_REQUIRED', '/^(?=.*[a-zA-Z])(?=.*\\d)(?=.*[!@#$%^&*(),.?\":{}|<>_#\\-+=§\\[\\]]).+$/');

// Define o codigo de respostas HTTP
define('HTTP_OK', 200);
define('HTTP_BAD_REQUEST', 400);
define('HTTP_UNAUTHORIZED', 401);
define('HTTP_CONFLICT', 409);
define('HTTP_UNPROCESSABLE_ENTITY', 422);
define('HTTP_INTERNAL_SERVER_ERROR', 500);
define('HTTP_BAD_GATEWAY', 502);

date_default_timezone_set('America/Sao_Paulo');

use Firebase\JWT\JWT;
use Firebase\JWT\Key;
use Firebase\JWT\ExpiredException;

use OpenApi\Attributes as OA;

require 'vendor/autoload.php';

header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, GET, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

#[OA\Info(
	title: 'ToostaoAapi',
	version: '1.0-Jormungandr',
	description: "API Agnóstica desenvolvida em CodeIgniter 3 para o ecossistema do Toostão. Centraliza os fluxos de autenticação, segurança e integração de dados corporativos utilizando tokens JWT para persistência de estado.",
	contact: new OA\Contact(
		name: "Suporte Técnico Toostão",
		email: "sandh.toostao@gmail.com"
	)
)]
#[OA\Server(
	url: 'https://toostao-jormungandr.up.railway.app/',
	description: 'Servidor de Produção (Railway)'
)]
#[OA\Server(
	url: 'http://localhost/toostao/ApiToostao/',
	description: 'Ambiente de Desenvolvimento Local'
)]
#[OA\Tag(
	name: 'Autenticação',
	description: 'OAs para controle de acesso, cadastro e recuperação de conta'
)]
#[OA\Tag(
	name: 'Interface (Views)',
	description: 'Rotas responsáveis por renderizar as páginas web no CodeIgniter'
)]
#[OA\SecurityScheme(
	securityScheme: 'bearerAuth',
	type: 'http',
	scheme: 'bearer',
	bearerFormat: 'JWT',
	description: 'Insira o token JWT retornado no login para acessar rotas protegidas'
)]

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

	#[OA\POST(
		path: '/Controller/cadastro',
		tags: ["Autenticação"],
		summary: "Realiza o cadastro de um novo usuário",
		requestBody: new OA\RequestBody(
			required: true,
			description: 'Dados necessários para a criação da conta',
			content: new OA\JsonContent(
				required: [
					'nome',
					'usuario',
					'Email',
					'senha'
				],
				properties: [
					new OA\Property(
						property: 'nome',
						type: 'string',
						minLength: 2,
						maxLength: 100,
						example: 'João Silva'
					),
					new OA\Property(
						property: 'usuario',
						type: 'string',
						minLength: 2,
						maxLength: 20,
						example: 'joaosilva'
					),
					new OA\Property(
						property: 'Email',
						type: 'string',
						format: 'email',
						minLength: 2,
						maxLength: 100,
						example: 'joao@email.com'
					),
					new OA\Property(
						property: 'senha',
						type: 'string',
						format: 'password',
						minLength: 12,
						maxLength: 100,
						description: 'A senha deve conter pelo menos uma letra, um número e um caractere especial.',
						example: 'Senha@Forte2026'
					)
				]
			)
		),
		responses: [
			new OA\Response(
				response: HTTP_OK,
				description: 'Cadastro realizado com sucesso',
				content: new OA\JsonContent(
					properties: [
						new OA\Property(
							property: 'mensagem',
							type: 'string',
							example: 'Cadastro realizado, verifique sua caixa de entrada ou ate o spam para confirmar o email'
						),
					]
				)
			),
			new OA\Response(
				response: HTTP_INTERNAL_SERVER_ERROR,
				description: 'Erro interno do servidor ao salvar registro',
				content: new OA\JsonContent(
					properties: [
						new OA\Property(
							property: 'mensagem',
							type: 'string',
							example: 'Erro ao criar usuário'
						),
					]
				)
			),
			new OA\Response(
				response: HTTP_CONFLICT,
				description: 'Conflito (Dados já existentes no banco)',
				content: new OA\JsonContent(
					properties: [
						new OA\Property(property: 'mensagem', type: 'string')
					],
					examples: [
						new OA\Examples(
							example: 'emailCadastrado',
							summary: 'E-mail em uso',
							value: ['mensagem' => 'Email ja cadastrado']
						),
						new OA\Examples(
							example: 'usuarioCadastrado',
							summary: 'Nome de usuário em uso',
							value: ['mensagem' => 'Usuário ja cadastrado']
						)
					]
				)
			),
			new OA\Response(
				response: HTTP_UNPROCESSABLE_ENTITY,
				description: 'Falha de validação dos dados enviados',
				content: new OA\JsonContent(
					properties: [
						new OA\Property(property: 'mensagem', type: 'string')
					],
					examples: [
						new OA\Examples(
							example: 'tamanhoInvalido',
							summary: 'Dados muito curtos',
							value: ['mensagem' => 'Nome, nome de usuário ou email inválidos']
						),
						new OA\Examples(
							example: 'senhaFraca',
							summary: 'Senha fora do padrão de segurança',
							value: ['mensagem' => 'Senha fraca ou inválida']
						)
					]
				)
			),
			new OA\Response(
				response: HTTP_BAD_REQUEST,
				description: 'Requisição inválida (Campos obrigatórios vazios ou ausentes)',
				content: new OA\JsonContent(
					properties: [
						new OA\Property(
							property: 'mensagem',
							type: 'string',
							example: 'preencha todos os campos'
						),
					]
				)
			),
		]
	)]

	public function cadastro()
	{
		$json = file_get_contents('php://input');
		$dados = json_decode($json, true);

		if (empty($dados)) {
			return $this->responder(HTTP_BAD_REQUEST, 'preencha todos os campos');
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
			return $this->responder(HTTP_UNPROCESSABLE_ENTITY, 'Nome, nome de usuário ou email inválidos');
		}

		if (
			!preg_match(PASSWORD_REQUIRED, $dados["senha"]) ||
			strlen($dados["senha"]) < 12 ||
			strlen($dados["senha"]) > 100
		) {
			return $this->responder(HTTP_UNPROCESSABLE_ENTITY, 'Senha fraca ou inválida');
		}

		$available = $this->Toostao_model->verify_users_existence($dados['usuario'], $dados['Email']);
		if ($available[1] == false) {
			return $this->responder(HTTP_CONFLICT, 'Email ja cadastrado');
		} else if ($available[0] == false) {
			return $this->responder(HTTP_CONFLICT, 'Usuário ja cadastrado');
		} else {
			$this->Toostao_model->cadastro_model($dadosUsuario);
			$verify = $this->Toostao_model->verify_user_creation($dados['usuario']);

			if ($verify->num_rows() === 0) {
				return $this->responder(HTTP_INTERNAL_SERVER_ERROR, 'Erro ao criar usuário');
			} else {
				$subject = "confirme o email";
				$body = "teste: clique no link para confirmar seu email:<br>" . LINK_VALIDAR_EMAIL . $codigo . "<br>caso não tenha sido voce não clique no link";
				$altbody = 'This is the body in plain text for non-HTML mail clients';
				$email = $this->sendEmail($dados['Email'], $subject, $body, $altbody);
				if ($email) {
					return $this->responder(HTTP_OK, "Cadastro realizado, verifique sua caixa de entrada ou ate o spam para confirmar o email");
				}
			}
		}
	}

	#[OA\POST(
		path: '/Controller/login',
		tags: ["Autenticação"],
		summary: "Autentica o usuário na aplicação",
		description: "Permite o acesso à plataforma de duas maneiras independentes: 
				1) Fornecendo Email e Senha no corpo da requisição (dispensa o uso de Token). 
				2) Enviando apenas o token JWT no cabeçalho 'Authorization: Bearer <token>' (dispensa o envio de dados no corpo). Ambas retornam um 'NewToken' válido por 2 dias.",
		security: [
			[], // Define que a rota pode ser acessada sem token (Uso com Email e Senha)
			['bearerAuth' => []] // Define a opção de autenticação via Token Bearer
		],
		requestBody: new OA\RequestBody(
			required: false,
			description: 'Obrigatório apenas caso não esteja enviando o token no cabeçalho Authorization.',
			content: new OA\JsonContent(
				required: [
					'Email',
					'Senha'
				],
				properties: [
					new OA\Property(
						property: 'Email',
						type: 'string',
						format: 'email',
						example: 'useremail@gmail.com'
					),
					new OA\Property(
						property: 'Senha',
						format: 'password',
						type: 'string',
						example: 'ss1ff23456ss#'
					)
				]
			)
		),
		responses: [
			new OA\Response(
				response: HTTP_OK,
				description: 'Login realizado com sucesso em qualquer uma das duas formas de autenticação',
				content: new OA\JsonContent(
					properties: [
						new OA\Property(
							property: 'mensagem',
							type: 'string',
							example: 'Login realizado'
						),
						new OA\Property(
							property: 'NewToken',
							type: 'string',
							example: 'eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJpc3MiOiJ0b29zdGF...'
						),
						new OA\Property(
							property: 'userID',
							type: 'integer',
							example: '67'
						)
					]
				)
			),
			new OA\Response(
				response: HTTP_BAD_REQUEST,
				description: 'Requisição inválida (Campos obrigatórios ausentes quando o token não é fornecido)',
				content: new OA\JsonContent(
					properties: [
						new OA\Property(
							property: 'mensagem',
							type: 'string',
						)
					],
					examples: [
						new OA\Examples(
							example: 'usuarioNaoEncontrado',
							summary: 'Usuário não localizado no banco',
							value: ['mensagem' => 'usuario não encontrado']
						),
						new OA\Examples(
							example: 'preencha os campos email e senha',
							summary: 'o usuario não preencheu os campos email ou senha',
							value: ['mensagem' => 'preencha os campos email e senha']
						)
					]
				)
			),
			new OA\Response(
				response: HTTP_UNAUTHORIZED,
				description: 'Falha de Autenticação (Credenciais incorretas ou token inválido/expirado)',
				content: new OA\JsonContent(
					properties: [
						new OA\Property(
							property: 'mensagem',
							type: 'string'
						)
					],
					examples: [
						new OA\Examples(
							example: 'credenciaisIncorretas',
							summary: 'E-mail ou senha inválidos',
							value: ['mensagem' => 'Senha ou email invalidos']
						),
						new OA\Examples(
							example: 'contaNaoVerificada',
							summary: 'E-mail ainda não validado',
							value: ['mensagem' => 'email ainda nao verificado']
						),
						new OA\Examples(
							example: 'tokenExpirado',
							summary: 'Token JWT enviado está expirado',
							value: ['mensagem' => 'Token expirado']
						)
					]
				)
			)
		]
	)]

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
			if ($user['status'] == false) {
				return $this->responder(HTTP_BAD_REQUEST, "usuario não encontrado");
			}
			$this->VerificarStatusDaConta($user["StatusDaConta"]);
			return $this->responder(HTTP_OK, 'Login realizado', ['NewToken' => $this->gerarToken($validarToken['sub']), 'userID' => $validarToken['sub']]);
		} else {
			if (empty($dados)) {
				return $this->responder(HTTP_BAD_REQUEST, 'preencha todos os campos dentro');
			} else {
				$userExistence = $this->Toostao_model->verify_users_existence(null, $dados['Email']);
				if ($userExistence) {
					$user = $this->Toostao_model->buscar_usuario(["Email" => $email], "users");
					if ($user['status'] == false) {
						return $this->responder(HTTP_BAD_REQUEST, "usuario não encontrado");
					}
					$this->VerificarStatusDaConta($user["StatusDaConta"]);
					if (empty($email) || empty($senhaDigitada)) {
						return $this->responder(HTTP_BAD_REQUEST, 'preencha os campos email e senha');
					}
					if (!$user) {
						return $this->responder(HTTP_UNAUTHORIZED, $invalido);
					}
					if (password_verify($senhaDigitada, $user['senha'])) {
						return $this->responder(HTTP_OK, 'Login realizado', ['NewToken' => $this->gerarToken($user['ID']), 'userID' => $user['ID']]);
					} else {
						return $this->responder(HTTP_UNAUTHORIZED, $invalido);
					}
				} else {
					return $this->responder(HTTP_UNAUTHORIZED, $invalido);
				}
			}
		}
	}

	public function SoftDeleteAccount()
	{
		$dados = $this->reciveDados();

		$userDB = $this->Toostao_model->buscar_usuario(["ID" => $dados["userID"]], "users");
		if ($userDB['status'] == false) {
			return $this->responder(HTTP_BAD_REQUEST, "usuario não encontrado");
		} else {
			$this->VerificarStatusDaConta($userDB["StatusDaConta"]);
			if (password_verify($dados["Senha"], $userDB['senha'])) {
				$token = hash('sha256', bin2hex(random_bytes(32)));
				$expirationDate  = date('Y-m-d', strtotime('+15 days'));

				$arrayCodigo = array(
					'userID' =>  $dados["userID"],
					'token' => $token,
					'expirationDate'  => $expirationDate
				);

				$link = LINK_SOFTDELETE . $token;

				$this->Toostao_model->SalvarCodigo($arrayCodigo, 'deleteaccount');
				$this->Toostao_model->updateStatus(['ID', $dados["userID"]], ['StatusDaConta' => 2], 'users');
				$subject = "foi voce quem deletou a conta no toostão";
				$body = "esse email foi enviado a voce porque alguem solicitou que essa conta fosse deletada caso não tenha sido voce entre no link e cancele confirmando sua com sua senha, voce tem quinze dias desde que esse email foi enviado para voce sendo a data limite " . $expirationDate . " apos essa data a conta sera deletada permanentemente: <br>" . $link;
				$altbody = "esse email foi enviado a voce porque alguem solicitou que essa conta fosse deletada caso não tenha sido voce entre no link e cancele confirmando sua com sua senha, voce tem quinze dias desde que esse email foi enviado para voce sendo a data limite a meia noite do dia " . $expirationDate . " apos essa data a conta sera deletada permanentemente: " . $link;
				$this->sendEmail($userDB["Email"], $subject, $body, $altbody);
				return $this->responder(HTTP_OK, "A sua conta foi deletada tendo ate 15 dias para recuperar (sendo deletada a meia noite de " . $expirationDate . ") a partir de agora caso queira cancelar e nao perder a conta para sempre basta entrar no link que foi enviado para o seu email e cancelar confirmando a sua senha");
			} else {
				return $this->responder(HTTP_UNAUTHORIZED, "Senha invalida");
			}
		}

		/*
			--1) Usuario aperta botão no front end para deletar conta coloca a senha para validar ser ele mesmo
			--2) O Back-End recebe os dados valida se a senha esta correta maybe(reutilizando a func Login)
			--3) cria um pedido de exclusao de conta com token, a chave extrangeira do id do usuario que fez o pedido de exclusão, com a data que vai expirar = nowdate + 15 days, e muda o os status da conta do user para 2
			5) envia um email avisando que a conta sera excluida permanentemanete em 15 dias  com um link para cancelar a exclusão da conta alem de mudar o is_valid da conta para 2 simolizando que a conta esta SoftDelete
			6) Apos os 15 dias deleta todos os dados da conta inclusive em outras tabelas como a de login se o usuario não cancelar
			7) Se o usuario entrar no link enviado por email e cancelar confirmando a senha dele muda o status da conta para 1 novamente
		*/
	}

	#[OA\POST(
		path: '/Controller/esqueciSenha',
		tags: ["Autenticação"],
		summary: "Solicita a redefinição de senha do usuário",
		description: "Inicia o fluxo de recuperação de conta. Recebe o e-mail do usuário, gera um token seguro com validade de 1 hora e dispara um e-mail contendo o link direto para a página de redefinição de senha.",
		requestBody: new OA\RequestBody(
			required: true,
			description: 'E-mail cadastrado na conta que deseja recuperar.',
			content: new OA\JsonContent(
				required: ['Email'],
				properties: [
					new OA\Property(
						property: 'Email',
						type: 'string',
						format: 'email',
						example: 'viniciusalfinito67@gmail.com'
					)
				]
			)
		),
		responses: [
			new OA\Response(
				response: HTTP_OK,
				description: 'E-mail de recuperação enviado com sucesso',
				content: new OA\JsonContent(
					properties: [
						new OA\Property(
							property: 'mensagem',
							type: 'string',
							example: 'verifique sua caixa de entrada ou ate o spam'
						)
					]
				)
			),
			new OA\Response(
				response: HTTP_BAD_REQUEST,
				description: 'Requisição inválida (Corpo vazio ou campo de e-mail ausente)',
				content: new OA\JsonContent(
					properties: [
						new OA\Property(
							property: 'mensagem',
							type: 'string',
							example: ''
						)
					],
					examples: [
						new OA\Examples(
							example: 'usuarioNaoEncontrado',
							summary: 'Usuário não localizado no banco',
							value: ['mensagem' => 'usuario não encontrado']
						),
						new OA\Examples(
							example: 'preencha os campos corretamente',
							summary: 'os campos de entrada não foram preenchidos corretamenta',
							value: ['mensagem' => 'preencha os campos corretamente']
						)
					]
				)
			),
			new OA\Response(
				response: HTTP_UNAUTHORIZED,
				description: 'Não autorizado (E-mail da conta ainda não foi verificado)',
				content: new OA\JsonContent(
					properties: [
						new OA\Property(
							property: 'mensagem',
							type: 'string',
							example: 'email ainda nao verificado'
						)
					]
				)
			),
			new OA\Response(
				response: HTTP_BAD_GATEWAY,
				description: 'Falha na comunicação com o provedor de e-mail externo',
				content: new OA\JsonContent(
					properties: [
						new OA\Property(
							property: 'mensagem',
							type: 'string'
						)
					],
					examples: [
						new OA\Examples(
							example: 'envioFalhou',
							summary: 'Erro no envio da mensagem',
							value: ['mensagem' => 'Message could not be sent.']
						),
						new OA\Examples(
							example: 'provedorEmail',
							summary: 'Falha no servidor SMTP/Resend',
							value: ['mensagem' => 'erro do servidor de email']
						)
					]
				)
			)
		]
	)]

	public function esqueciSenha()
	{
		//1). Recebeu o pedido com o E-mail para enviar o codigo e que o usuario ja tem uma conta
		$json = file_get_contents('php://input');
		$dados = json_decode($json, true);

		if (!$dados) {
			return $this->responder(HTTP_BAD_REQUEST, 'preencha os campos corretamente');
		}

		$emailQuery = ["Email" => $dados['Email']];

		//1.2). verifica se ja existe
		//procura no banco de dados
		$VerificarUser = $this->Toostao_model->buscar_usuario($emailQuery, "users");
		/*if ($VerificarUser['status'] == false) {
			return $this->responder(HTTP_BAD_REQUEST, "usuario não encontrado");
		}*/
		$this->VerificarStatusDaConta($VerificarUser["StatusDaConta"]);
		//2). Cria um codigo de identificação de 32 digitos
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
			return $this->responder(HTTP_OK, "verifique sua caixa de entrada ou ate o spam");
		}
		/*
		4). O usuario informa o codigo
		5). compara o codigo criado com o que o usuario retornou e se forem iguais o usuario realmente tem aquele email

		67). mais para frente adicionar um sistema que conecta com os aplicativos authenticadores
		*/
	}

	#[OA\POST(
		path: '/Controller/ResetPassword',
		tags: ["Autenticação"],
		summary: "Efetiva a redefinição de senha do usuário",
		description: "Recebe o token de autorização, o ID do usuário e a nova senha informada na interface web. Valida se os requisitos mínimos de segurança foram atendidos, se o token expirou e se a nova senha difere da anterior antes de atualizar o banco de dados.",
		requestBody: new OA\RequestBody(
			required: true,
			description: 'Dados necessários para realizar a troca de senha.',
			content: new OA\JsonContent(
				required: [
					'token',
					'Senha',
					'Senha2',
					'userId'
				],
				properties: [
					new OA\Property(
						property: 'token',
						type: 'string',
						description: 'Token de segurança recebido via e-mail',
						example: 'MeuToken'
					),
					new OA\Property(
						property: 'Senha',
						type: 'string',
						format: 'password',
						minLength: 12,
						maxLength: 100,
						description: 'Nova senha obedecendo aos critérios de segurança',
						example: 'MinhaNovaSenha@123'
					),
					new OA\Property(
						property: 'Senha2',
						type: 'string',
						format: 'password',
						minLength: 12,
						maxLength: 100,
						description: 'Confirmação idêntica da nova senha',
						example: 'MinhaNovaSenha@123'
					),
					new OA\Property(
						property: 'userId',
						type: 'string',
						description: 'Identificador numérico do usuário',
						example: '21'
					)
				]
			)
		),
		responses: [
			new OA\Response(
				response: HTTP_OK,
				description: 'Senha redefinida com sucesso',
				content: new OA\JsonContent(
					properties: [
						new OA\Property(
							property: 'mensagem',
							type: 'string',
							example: 'senha trocada'
						)
					]
				)
			),
			new OA\Response(
				response: HTTP_BAD_REQUEST,
				description: 'Requisição inválida por falha nas regras de negócio ou de consistência',
				content: new OA\JsonContent(
					properties: [
						new OA\Property(
							property: 'mensagem',
							type: 'string'
						)
					],
					examples: [
						new OA\Examples(
							example: 'senhasDiferentes',
							summary: 'Confirmação de senhas falhou',
							value: ['mensagem' => 'as senhas não batem']
						),
						new OA\Examples(
							example: 'senhaIgualAnterior',
							summary: 'Reutilização de senha antiga',
							value: ['mensagem' => 'senha igual a anterior']
						),
						new OA\Examples(
							example: 'preencha todos os campos',
							summary: 'o usuario não preencheu todos os campos corretamente',
							value: ['mensagem' => 'senha igual a anterior']
						),
						new OA\Examples(
							example: 'usuarioNaoEncontrado',
							summary: 'Usuário não localizado no banco',
							value: ['mensagem' => 'usuario não encontrado']
						)
					]
				)
			),
			new OA\Response(
				response: HTTP_UNAUTHORIZED,
				description: 'Não autorizado (Token de redefinição inválido, expirado ou conta não verificada)',
				content: new OA\JsonContent(
					properties: [
						new OA\Property(
							property: 'mensagem',
							type: 'string'
						)
					],
					examples: [
						new OA\Examples(
							example: 'tempoExpirado',
							summary: 'Token de redefinição expirou',
							value: ['mensagem' => 'Tempo expirado']
						),
						new OA\Examples(
							example: 'contaNaoVerificada',
							summary: 'E-mail da conta ainda não validado',
							value: ['mensagem' => 'email ainda nao verificado']
						)
					]
				)
			),
			new OA\Response(
				response: HTTP_UNPROCESSABLE_ENTITY,
				description: 'Entidade processável (Senha enviada não atende aos requisitos mínimos de segurança)',
				content: new OA\JsonContent(
					properties: [
						new OA\Property(
							property: 'mensagem',
							type: 'string',
							example: 'senha fraca'
						)
					]
				)
			),
			new OA\Response(
				response: HTTP_INTERNAL_SERVER_ERROR,
				description: 'Erro interno no banco de dados ao tentar persistir a nova senha',
				content: new OA\JsonContent(
					properties: [
						new OA\Property(
							property: 'mensagem',
							type: 'string',
							example: 'erro ao trocar a senha'
						)
					]
				)
			)
		]
	)]

	public function ResetPassword()
	{
		$json = file_get_contents('php://input');
		$dados = json_decode($json, true);
		if (empty($dados["Senha"]) || empty($dados["Senha2"]) || empty($dados["token"]) || empty($dados["userId"])) {
			return $this->responder(HTTP_BAD_REQUEST, 'preencha todos os campos');
		}
		//bobinobis
		if (
			!preg_match(PASSWORD_REQUIRED, $dados["Senha"]) ||
			strlen($dados["Senha"]) < 12 ||
			strlen($dados["Senha"]) > 100
		) {
			return $this->responder(HTTP_UNPROCESSABLE_ENTITY, 'senha fraca');
		}

		$Senha = password_hash($dados["Senha"], PASSWORD_DEFAULT);
		$userId = ["ID" => $dados["userId"]];
		$codigoUser = $dados["token"];

		$Senhaigual = $this->Toostao_model->buscar_usuario($userId, "users");
		if ($Senhaigual['status'] == false) {
			return $this->responder(HTTP_BAD_REQUEST, "usuario não encontrado");
		}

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
							$this->Toostao_model->updateStatus(['idUser', $Senhaigual["ID"]], ['isValid' => 0], 'changepassword');
							return $this->responder(HTTP_OK, 'senha trocada');
						} else {
							return $this->responder(HTTP_INTERNAL_SERVER_ERROR, 'erro ao trocar a senha');
						}
					} else {
						return $this->responder(HTTP_UNAUTHORIZED, 'Tempo expirado');
					}
				} else {
					return $this->responder(HTTP_BAD_REQUEST, 'senha igual a anterior');
				}
			} else {
				return $this->responder(HTTP_BAD_REQUEST, 'as senhas não batem');
			}
		} else {
			return $this->responder(HTTP_UNAUTHORIZED, 'Tempo expirado');
		}
	}

	#[OA\POST(
		path: '/Controller/ValidarEmail',
		tags: ["Autenticação"],
		summary: "Ativa a conta do usuário através da validação de e-mail",
		description: "Recebe o token de ativação enviado originalmente para o e-mail do usuário no momento do cadastro. Se o token foi localizado e válido, altera o status da conta para ativo ('1') no banco de dados e envia um e-mail de confirmação.",
		requestBody: new OA\RequestBody(
			required: true,
			description: 'Token seguro de ativação da conta.',
			content: new OA\JsonContent(
				required: [
					'token'
				],
				properties: [
					new OA\Property(
						property: 'token',
						type: 'string',
						description: 'Hash SHA-256 gerado automaticamente durante o cadastro do usuário.',
						example: 'b3faa340d2fa8fd8481e22d6f76bdd52430406d5a3f72f7897a105a5d38bd751'
					)
				]
			)
		),
		responses: [
			new OA\Response(
				response: HTTP_OK,
				description: 'Conta de usuário ativada e verified com sucesso',
				content: new OA\JsonContent(
					properties: [
						new OA\Property(
							property: 'mensagem',
							type: 'string',
							example: 'conta verificada'
						)
					]
				)
			),
			new OA\Response(
				response: HTTP_BAD_REQUEST,
				description: 'Requisição inválida (A conta já foi validada anteriormente)',
				content: new OA\JsonContent(
					properties: [
						new OA\Property(
							property: 'mensagem',
							type: 'string',
						)
					],
					examples: [
						new OA\Examples(
							example: 'preencha todos os campos',
							summary: 'o usuario não preencheu todos os campos corretamente',
							value: ['mensagem' => 'senha igual a anterior']
						),
						new OA\Examples(
							example: 'usuarioNaoEncontrado',
							summary: 'Usuário não localizado no banco',
							value: ['mensagem' => 'usuario não encontrado']
						)
					]
				)
			),
			new OA\Response(
				response: HTTP_UNAUTHORIZED,
				description: 'Falha de autorização (O token fornecido é inválido, foi malformado ou não existe no banco)',
				content: new OA\JsonContent(
					properties: [
						new OA\Property(
							property: 'mensagem',
							type: 'string',
							example: 'codigo invalido'
						)
					]
				)
			)
		]
	)]

	public function ValidarEmail()
	{
		$json = file_get_contents('php://input');
		$dados = json_decode($json, true);

		if (empty($dados["token"])) {
			return $this->responder(HTTP_BAD_REQUEST, 'preencha todos os campos');
		}

		$indice = ["StatusDaContaToken" => $dados['token']];

		$user = $this->Toostao_model->buscar_usuario($indice, "users");
		if ($user["status"] == false) {
			return $this->responder(HTTP_BAD_REQUEST, "usuario não encontrado");
		}
		if ($user["status"] == false) {
			$this->responder(HTTP_UNAUTHORIZED, "codigo invalido");
		} else {
			if ($user["StatusDaConta"] == 0) {
				$where = array('ID', $user["ID"]);
				$update = array('StatusDaConta' => "1");

				if ($user == false) {
					$this->responder(HTTP_UNAUTHORIZED, "codigo invalido");
				} else {
					$this->Toostao_model->updateStatus($where, $update, "users");
					$subject = "seu email foi verificado";
					$body = "seu email foi verificado com sucesso";
					$altbody = 'This is the body in plain text for non-HTML mail clients';

					$this->sendEmail($user['Email'], $subject, $body, $altbody);
					return $this->responder(HTTP_OK, "conta verificada");
				}
			} else {
				return $this->responder(HTTP_BAD_REQUEST, "a conta ja foi verificada antes");
			}
		}
	}

	public function CancelSoftDelete()
	{
		$dados = $this->reciveDados();
		$userDB = $this->Toostao_model->buscar_usuario(["ID" => $dados["userID"]], "users");
		if ($userDB['status'] == false) {
			return $this->responder(HTTP_BAD_REQUEST, "usuario não encontrado");
		} else {
			if (password_verify($dados["Senha"], $userDB['senha'])) {
				$this->Toostao_model->updateStatus(['ID', $dados["userID"]], ['StatusDaConta' => 1], 'users');
				//varificar o ultimo pedido de deleta da conta esta com o is valid == 0
				$this->Toostao_model->updateStatus2(['userID', $dados["userID"]], ['isValid' => 0], 'deleteaccount');
				return $this->responder(HTTP_OK, "conta recuperada com sucesso");
			} else {
				return $this->responder(HTTP_UNAUTHORIZED, "Senha invalida");
			}
		}
	}

	#[OA\Get(
		path: '/Controller/viewValidarEmail',
		tags: ["Interface (Views)"],
		summary: "Renderiza a página visual de validação de e-mail",
		description: "OA acessado quando o usuário clica no link de ativação enviado para o e-mail dele. Captura o token via parâmetro de URL e exibe a tela onde ele poderá confirmar a ativação da conta.",
		parameters: [
			new OA\Parameter(
				name: 'token',
				in: 'query',
				required: true,
				description: 'Token de validação enviado originalmente por e-mail.',
				schema: new OA\Schema(
					type: 'string',
					example: 'b3faa340d2fa8fd8481e22d6f...'
				),
			)
		],
		responses: [
			new OA\Response(
				response: HTTP_OK,
				description: 'Página HTML carregada com sucesso.'
			)
		]
	)]

	public function viewValidarEmail()
	{
		$token = $this->input->get('token');
		if (empty($token)) {
			exit;
		}
		http_response_code(HTTP_OK);
		return $this->load->view('ValidarEmail_view', ['token' => $token]);
	}

	public function viewCancelSoftDelete()
	{
		$token = $this->input->get('token');
		$userId = $this->Toostao_model->getUserIdByTokenHash($token, "deleteaccount");
		if ($userId) {
			http_response_code(HTTP_OK);
			return $this->load->view('CancelSoftDelete_view', ['token' => $token, 'userId' => $userId]);
		}
		return $this->load->view(
			'erro_view',
			[
				'title' => "Erro ao cancelar o delete da conta",
				'title2' => "Não foi possível cancelar o delete da conta",
				'paragrafo' => "Ocorreu um erro inesperado ao processar sua solicitação. Verifique os dados informados e tente novamente.",
				'errorCode' => "ERRO_CANCELSOFTDELETE"
			]
		);
	}

	#[OA\Get(
		path: '/Controller/viewResetPassword',
		tags: ["Interface (Views)"],
		summary: "Renderiza a página visual de redefinição de senha",
		description: "OA acessado pelo link de recuperação enviado ao e-mail. O método busca o ID do usuário associado ao token no banco de dados. Caso o token seja válido, renderiza o formulário de alteração de senha; caso contrário, exibe uma interface de erro.",
		parameters: [
			new OA\Parameter(
				name: 'token',
				in: 'query',
				required: true,
				description: 'Token de recuperação de senha gerado temporariamente.',
				schema: new OA\Schema(
					type: 'string',
					example: 'MeuToken'
				),
			)
		],
		responses: [
			new OA\Response(
				response: HTTP_OK,
				description: 'Página HTML do formulário de nova senha ou página de erro carregada com sucesso.'
			)
		]
	)]

	public function viewResetPassword()
	{
		$token = $this->input->get('token');
		$userId = $this->Toostao_model->getUserIdByTokenHash($token, "changepassword");
		if ($userId) {
			http_response_code(HTTP_OK);
			return $this->load->view('resetPassword_view', ['token' => $token, 'userId' => $userId]);
		}
		return $this->load->view(
			'erro_view',
			[
				'title' => "Erro ao cancelar o delete da conta",
				'title2' => "Não foi possível cancelar o delete da conta",
				'paragrafo' => "Ocorreu um erro inesperado ao processar sua solicitação. Verifique os dados informados e tente novamente.",
				'errorCode' => "ERRO_CANCELSOFTDELETE"
			]
		);
	}

	////////////////////////////////////
	/*Private function (Funcionam)*/
	////////////////////////////////////

	private function reciveDados()
	{
		$json = file_get_contents('php://input');
		$dados = json_decode($json, true);

		if (empty($dados)) {
			return $this->responder(HTTP_BAD_REQUEST, 'preencha todos os campos');
		}
		return $dados;
	}

	private function responder(int $status, string $mensagem, array $extra = [])
	{
		//Ropopinpim. Author: Kennedy Roberto
		//header('Content-Type: application/json');
		http_response_code($status);
		echo json_encode(array_merge(['mensagem' => $mensagem], $extra));
	}

	private function validarToken(string $token)
	{
		try {
			$decoded = (array) JWT::decode($token, new Key(JWT_SECRET, 'HS256'));
			return $decoded;
		} catch (ExpiredException $e) {
			$this->responder(HTTP_UNAUTHORIZED, "Token expirado");
			exit;
		} catch (\Exception $e) {
			$this->responder(HTTP_UNAUTHORIZED, "Token invalido");
			exit;
		}
	}

	private function gerarToken(string $userID)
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
	}

	private function sendEmail(string $email, string $subject, string $body, string $altbody)
	{
		$resend = Resend::client(RESEND_MAIL_API_KEY);
		try {
			$result = $resend->emails->send([
				'from' => DEVELOPMENT_EMAIL,
				'to' => PRODUCTION_EMAIL/*$email*/,
				'subject' => $subject,
				'html' => $body,
				'text' => $altbody
			]);
			return [true, $result];
		} catch (Exception $e) {
			$erro = [htmlspecialchars($e->getMessage())];
			return $this->responder(HTTP_BAD_GATEWAY, "Nao foi possivel enviar o email", $erro);
		}
	}

	private function VerificarStatusDaConta(string $StatusDaConta)
	{
		if ($StatusDaConta == 0) {
			$this->responder(HTTP_UNAUTHORIZED, "email ainda nao verificado");
			exit;
		} else if ($StatusDaConta == 2) {
			$this->responder(HTTP_UNAUTHORIZED, "conta deletada impossivel proseguir");
			exit;
		} else {
			return true;
		}
	}
}
