<?php
defined('BASEPATH') or exit('Access denied!');

if (!defined('JWT_SECRET')) define('JWT_SECRET', $_ENV['JWT_SECRET'] ?? getenv('JWT_SECRET') ?: '');
if (!defined('LINK_VERIFY_EMAIL')) define('LINK_VERIFY_EMAIL', $_ENV['LINK_VERIFY_EMAIL'] ?? getenv('LINK_VERIFY_EMAIL') ?: '');
if (!defined('LINK_RESET_PASSWORD')) define('LINK_RESET_PASSWORD', $_ENV['LINK_RESET_PASSWORD'] ?? getenv('LINK_RESET_PASSWORD') ?: '');
if (!defined('RESEND_MAIL_API_KEY')) define('RESEND_MAIL_API_KEY', $_ENV['RESEND_MAIL_API_KEY'] ?? getenv('RESEND_MAIL_API_KEY') ?: '');
if (!defined('PRODUCTION_EMAIL')) define('PRODUCTION_EMAIL', $_ENV['PRODUCTION_EMAIL'] ?? getenv('PRODUCTION_EMAIL') ?: '');
if (!defined('DEVELOPMENT_EMAIL')) define('DEVELOPMENT_EMAIL', $_ENV['DEVELOPMENT_EMAIL'] ?? getenv('DEVELOPMENT_EMAIL') ?: '');
if (!defined('LINK_SOFTDELETE')) define('LINK_SOFTDELETE', $_ENV['LINK_SOFTDELETE'] ?? getenv('LINK_SOFTDELETE') ?: '');
if (!defined('DELETE_PASSWORD')) define('DELETE_PASSWORD', $_ENV['DELETE_PASSWORD'] ?? getenv('DELETE_PASSWORD') ?: '');
define('PASSWORD_REQUIRED', '/^(?=.*[a-zA-Z])(?=.*\\d)(?=.*[!@#$%^&*(),.?\":{}|<>_#\\-+=§\\[\\]]).+$/');

// Define HTTP response codes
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

require_once FCPATH . 'vendor/autoload.php';

header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, GET, PUT, PATCH, DELETE, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');

#[OA\Info(
	title: 'ToostaoAapi',
	version: '1.0-Jormungandr',
	description: "API developed in CodeIgniter 3 for the Toostão ecosystem. It centralizes authentication, security, and corporate data integration workflows, utilizing JWT tokens for state persistence.",
	contact: new OA\Contact(
		name: "Toostão Technical Support",
		email: "sandh.toostao@gmail.com"
	)
)]
#[OA\Server(
	url: 'https://toostao-jormungandr.up.railway.app/',
	description: 'Production Server (Railway)'
)]
#[OA\Server(
	url: 'http://localhost/toostao/ApiToostao/',
	description: 'Local Development Environment'
)]
#[OA\Tag(
	name: 'Authentication',
	description: 'API operations for access control, registration, and account recovery'
)]
#[OA\Tag(
	name: 'Interface (Views)',
	description: 'Routes responsible for rendering web pages in CodeIgniter'
)]
#[OA\SecurityScheme(
	securityScheme: 'bearerAuth',
	type: 'http',
	scheme: 'bearer',
	bearerFormat: 'JWT',
	description: 'Enter the JWT token returned upon login to access protected routes.'
)]

class Controller extends CI_Controller
{
	public function __construct()
	{
		parent::__construct();
		if (($_SERVER['REQUEST_METHOD'] ?? '') === 'OPTIONS') {
			http_response_code(204);
			exit;
		}
		$this->load->helper('url');
		$this->load->model('Toostao_model');
		$this->load->library('PluggyService');
	}

	////////////////////////////////////
	/*Public function*/
	////////////////////////////////////

	#[OA\POST(
		path: '/Controller/register',
		tags: ["Authentication"],
		summary: "Registers a new user",
		requestBody: new OA\RequestBody(
			required: true,
			description: 'Information required to create the account',
			content: new OA\JsonContent(
				required: [
					'name',
					'username',
					'email',
					'password'
				],
				properties: [
					new OA\Property(
						property: 'name',
						type: 'string',
						minLength: 2,
						maxLength: 100,
						example: 'John Smith'
					),
					new OA\Property(
						property: 'username',
						type: 'string',
						minLength: 2,
						maxLength: 20,
						example: 'johnsmith'
					),
					new OA\Property(
						property: 'email',
						type: 'string',
						format: 'email',
						minLength: 2,
						maxLength: 100,
						example: 'john@example.com'
					),
					new OA\Property(
						property: 'password',
						type: 'string',
						format: 'password',
						minLength: 12,
						maxLength: 100,
						description: 'The password must contain at least one letter, one number, and one special character.',
						example: 'StrongPassword@2026'
					)
				]
			)
		),
		responses: [
			new OA\Response(
				response: HTTP_OK,
				description: 'Registration completed successfully',
				content: new OA\JsonContent(
					properties: [
						new OA\Property(
							property: 'message',
							type: 'string',
							example: 'Registration completed. Check your inbox or spam folder to verify your email.'
						),
					]
				)
			),
			new OA\Response(
				response: HTTP_INTERNAL_SERVER_ERROR,
				description: 'Internal server error while saving the record',
				content: new OA\JsonContent(
					properties: [
						new OA\Property(
							property: 'message',
							type: 'string',
							example: 'Error creating user'
						),
					]
				)
			),
			new OA\Response(
				response: HTTP_CONFLICT,
				description: 'Conflict (data already exists in the database)',
				content: new OA\JsonContent(
					properties: [
						new OA\Property(property: 'message', type: 'string')
					],
					examples: [
						new OA\Examples(
							example: 'emailAlreadyRegistered',
							summary: 'Email is already in use',
							value: ['message' => 'Email is already registered']
						),
						new OA\Examples(
							example: 'usernameAlreadyRegistered',
							summary: 'Username is already in use',
							value: ['message' => 'Username is already registered']
						)
					]
				)
			),
			new OA\Response(
				response: HTTP_UNPROCESSABLE_ENTITY,
				description: 'Request data validation failed',
				content: new OA\JsonContent(
					properties: [
						new OA\Property(property: 'message', type: 'string')
					],
					examples: [
						new OA\Examples(
							example: 'invalidLength',
							summary: 'Input is too short',
							value: ['message' => 'Name, username, or email is invalid']
						),
						new OA\Examples(
							example: 'weakPassword',
							summary: 'Password does not meet security requirements',
							value: ['message' => 'Password is weak or invalid']
						)
					]
				)
			),
			new OA\Response(
				response: HTTP_BAD_REQUEST,
				description: 'Invalid request (required fields are empty or missing)',
				content: new OA\JsonContent(
					properties: [
						new OA\Property(
							property: 'message',
							type: 'string',
							example: 'Please fill in all fields'
						),
					]
				)
			),
		]
	)]

	public function register()
	{
		$json = file_get_contents('php://input');
		$data = json_decode($json, true);

		if (empty($data)) {
			return $this->respond(HTTP_BAD_REQUEST, 'Please fill in all fields');
		}

		$code = bin2hex(random_bytes(32));
		$code = hash('sha256', $code);

		$userData = [
			'name' => $data['name'],
			'username' => $data['username'],
			'email' => $data['email'],
			'password_hash' => password_hash($data["password"], PASSWORD_DEFAULT),
			'account_status_token' => $code
		];

		if (
			(strlen($data['name']) < 2 || strlen($data['name']) > 100) ||
			(strlen($data['username']) < 2 || strlen($data['username']) > 20) ||
			(strlen($data['email']) < 2 || strlen($data['email']) > 100)
		) {
			return $this->respond(HTTP_UNPROCESSABLE_ENTITY, 'Name, username, or email is invalid');
		}

		if (
			!preg_match(PASSWORD_REQUIRED, $data["password"]) ||
			strlen($data["password"]) < 12 ||
			strlen($data["password"]) > 100
		) {
			return $this->respond(HTTP_UNPROCESSABLE_ENTITY, 'Password is weak or invalid');
		}

		$available = $this->Toostao_model->areUserCredentialsAvailable($data['username'], $data['email']);
		if ($available[1] == false) {
			return $this->respond(HTTP_CONFLICT, 'Email is already registered');
		} else if ($available[0] == false) {
			return $this->respond(HTTP_CONFLICT, 'Username is already registered');
		} else {
			$this->Toostao_model->createUser($userData);
			$verify = $this->Toostao_model->findUserByUsername($data['username']);

			if ($verify->num_rows() === 0) {
				return $this->respond(HTTP_INTERNAL_SERVER_ERROR, 'Error creating user');
			} else {
				$subject = 'Verify your email address';
				$body = 'Click the link to verify your email address:<br>' . LINK_VERIFY_EMAIL . $code . '<br>If you did not request this, do not click the link.';
				$altbody = 'This is the body in plain text for non-HTML mail clients';
				$email = $this->sendEmail($data['email'], $subject, $body, $altbody);
				if ($email) {
					return $this->respond(HTTP_OK, "Registration completed. Check your inbox or spam folder to verify your email.");
				}
			}
		}
	}

	#[OA\POST(
		path: '/Controller/login',
		tags: ["Authentication"],
		summary: 'Authenticates the user',
		description: 'Access the platform either by providing an email address and password in the request body, or by sending a JWT in the Authorization header. Both methods return a new token valid for 2 days.',
		security: [
			[],
			['bearerAuth' => []]
		],
		requestBody: new OA\RequestBody(
			required: false,
			description: 'Required only when no token is sent in the Authorization header.',
			content: new OA\JsonContent(
				required: [
					'email',
					'password'
				],
				properties: [
					new OA\Property(
						property: 'email',
						type: 'string',
						format: 'email',
						example: 'useremail@gmail.com'
					),
					new OA\Property(
						property: 'password',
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
				description: 'Login succeeded using either authentication method',
				content: new OA\JsonContent(
					properties: [
						new OA\Property(
							property: 'message',
							type: 'string',
							example: 'Login successful'
						),
						new OA\Property(
							property: 'new_token',
							type: 'string',
							example: 'eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJpc3MiOiJ0b29zdGF...'
						),
						new OA\Property(
							property: 'user_id',
							type: 'integer',
							example: '67'
						)
					]
				)
			),
			new OA\Response(
				response: HTTP_BAD_REQUEST,
				description: 'Invalid request (required fields are missing when no token is provided)',
				content: new OA\JsonContent(
					properties: [
						new OA\Property(
							property: 'message',
							type: 'string',
						)
					],
					examples: [
						new OA\Examples(
							example: 'userNotFound',
							summary: 'User was not found in the database',
							value: ['message' => 'User not found']
						),
						new OA\Examples(
							example: 'missingCredentials',
							summary: 'Email and password were not provided',
							value: ['message' => 'Please enter your email and password']
						)
					]
				)
			),
			new OA\Response(
				response: HTTP_UNAUTHORIZED,
				description: 'Authentication failed (credentials are incorrect or the token is invalid or expired)',
				content: new OA\JsonContent(
					properties: [
						new OA\Property(
							property: 'message',
							type: 'string'
						)
					],
					examples: [
						new OA\Examples(
							example: 'invalidCredentials',
							summary: 'Email or password is invalid',
							value: ['message' => 'Invalid email or password']
						),
						new OA\Examples(
							example: 'accountNotVerified',
							summary: 'Email has not been verified',
							value: ['message' => 'Email address has not been verified']
						),
						new OA\Examples(
							example: 'tokenExpired',
							summary: 'The provided JWT has expired',
							value: ['message' => 'Token has expired']
						)
					]
				)
			)
		]
	)]

	public function login()
	{
		$json = file_get_contents('php://input');
		$data = json_decode($json, true);

		$email = trim($data['email'] ?? '');
		$enteredPassword = $data['password'] ?? '';
		$invalidCredentialsMessage = 'Invalid email or password';
		$validateToken = "";

		$headers = $_SERVER['HTTP_AUTHORIZATION'] ?? '';
		if ($headers !== '') {

			// Formato esperado: "Bearer <token>"
			$token = str_replace('Bearer ', '', $headers);
			$decodedToken = $this->validateToken($token);
			$criteria = ['id' => $decodedToken['sub']];
			$user = $this->Toostao_model->findUser($criteria, 'users');
			if ($user['success'] === false) {
				return $this->respond(HTTP_BAD_REQUEST, 'User not found');
			}
			$this->ensureAccountIsActive($user['account_status']);
			return $this->respond(HTTP_OK, 'Login successful', [
    			'new_token' => $this->generateToken($decodedToken['sub']),
    			'user_id'   => $decodedToken['sub'],
    			'username'  => $user['username'] ?? null,
    			'name'      => $user['name'] ?? null,
			]);
		} else {
			if (empty($data)) {
				return $this->respond(HTTP_BAD_REQUEST, 'Please fill in all fields');
			} else {
				if (empty($email) || empty($enteredPassword)) {
					return $this->respond(HTTP_BAD_REQUEST, 'Please enter your email and password');
				}
				$userExistence = $this->Toostao_model->areUserCredentialsAvailable(null, $data['email']);
				if (!$userExistence[1]) {
					$user = $this->Toostao_model->findUser(['email' => $email], 'users');
					if ($user['success'] === false) {
						return $this->respond(HTTP_BAD_REQUEST, 'User not found');
					}
					$this->ensureAccountIsActive($user['account_status']);
					if (!$user) {
						return $this->respond(HTTP_UNAUTHORIZED, $invalidCredentialsMessage);
					}
					if (password_verify($enteredPassword, $user['password_hash'])) {
						return $this->respond(HTTP_OK, 'Login successful', [
    						'new_token' => $this->generateToken($user['id']),
    						'user_id'   => $user['id'],
    						'username'  => $user['username'] ?? null,
    						'name'      => $user['name'] ?? null,
						]);
					} else {
						return $this->respond(HTTP_UNAUTHORIZED, $invalidCredentialsMessage);
					}
				} else {
					return $this->respond(HTTP_UNAUTHORIZED, $invalidCredentialsMessage);
				}
			}
		}
	}

		public function updateUsername()
	{
		$headers = $_SERVER['HTTP_AUTHORIZATION'] ?? '';
		if ($headers === '') {
			return $this->respond(HTTP_UNAUTHORIZED, 'Invalid token');
		}

		$token = str_replace('Bearer ', '', $headers);
		$decodedToken = $this->validateToken($token);

		$data = $this->receiveRequestData();
		$username = trim($data['username'] ?? '');

		if (strlen($username) < 2 || strlen($username) > 20) {
			return $this->respond(HTTP_UNPROCESSABLE_ENTITY, 'Name, username, or email is invalid');
		}

		$user = $this->Toostao_model->findUser(['id' => $decodedToken['sub']], 'users');
		if ($user['success'] === false) {
			return $this->respond(HTTP_BAD_REQUEST, 'User not found');
		}
		$this->ensureAccountIsActive($user['account_status']);

		if ($user['username'] === $username) {
			return $this->respond(HTTP_OK, 'Username updated', ['username' => $username]);
		}

		$exists = $this->Toostao_model->findUserByUsername($username);
		if ($exists->num_rows() > 0) {
			return $this->respond(HTTP_CONFLICT, 'Username is already registered');
		}

		$this->Toostao_model->updateLatestStatus(['id', $user['id']], ['username' => $username], 'users');

		return $this->respond(HTTP_OK, 'Username updated', ['username' => $username]);
	}

	public function requestAccountDeletion()
	{
		$data = $this->receiveRequestData();

		$userRecord = $this->Toostao_model->findUser(["id" => $data["user_id"]], "users");
		if ($userRecord['success'] === false) {
			return $this->respond(HTTP_BAD_REQUEST, 'User not found');
		} else {
			if (password_verify($data["password"], $userRecord['password_hash'])) {
				$this->ensureAccountIsActive($userRecord["account_status"]);
				$token = hash('sha256', bin2hex(random_bytes(32)));
				$expirationDate = date('Y-m-d', strtotime('+15 days'));

				$tokenData = [
					'user_id' => $data["user_id"],
					'token' => $token,
					'expiration_date' => $expirationDate
				];

				$link = LINK_SOFTDELETE . $token;

				$this->Toostao_model->saveToken($tokenData, 'account_deletion_tokens');
				$this->Toostao_model->updateLatestStatus(['id', $data["user_id"]], ['account_status' => 2], 'users');
				$subject = 'Account deletion request';
				$body = 'We received a request to delete your account. If you did not request this, use the link below to cancel it and confirm with your password. You have 15 days to cancel; the account will be permanently deleted on ' . $expirationDate . ':<br>' . $link;
				$altbody = 'We received a request to delete your account. If you did not request this, use the link below to cancel it and confirm with your password. You have 15 days to cancel; the account will be permanently deleted on ' . $expirationDate . ': ' . $link;
				$this->sendEmail($userRecord["email"], $subject, $body, $altbody);
				return $this->respond(HTTP_OK, 'Your account is scheduled for deletion. You have 15 days to recover it by opening the link sent to your email and confirming your password. The account will be permanently deleted on ' . $expirationDate . '.');
			} else {
				return $this->respond(HTTP_UNAUTHORIZED, 'Invalid password');
			}
		}
	}

	#[OA\POST(
		path: '/Controller/requestPasswordReset',
		tags: ["Authentication"],
		summary: 'Requests a password reset',
		description: 'Starts the account recovery process. Receives the user email, generates a secure token valid for one hour, and sends an email with a direct link to the password reset page.',
		requestBody: new OA\RequestBody(
			required: true,
			description: 'Email address registered to the account to recover.',
			content: new OA\JsonContent(
				required: ['email'],
				properties: [
					new OA\Property(
						property: 'email',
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
				description: 'Password reset email sent successfully',
				content: new OA\JsonContent(
					properties: [
						new OA\Property(
							property: 'message',
							type: 'string',
							example: 'Check your inbox or spam folder.'
						)
					]
				)
			),
			new OA\Response(
				response: HTTP_BAD_REQUEST,
				description: 'Invalid request (empty body or missing email field)',
				content: new OA\JsonContent(
					properties: [
						new OA\Property(
							property: 'message',
							type: 'string',
							example: ''
						)
					],
					examples: [
						new OA\Examples(
							example: 'userNotFound',
							summary: 'User was not found in the database',
							value: ['message' => 'User not found']
						),
						new OA\Examples(
							example: 'missingFields',
							summary: 'Required fields were not provided',
							value: ['message' => 'Please fill in all fields']
						)
					]
				)
			),
			new OA\Response(
				response: HTTP_UNAUTHORIZED,
				description: 'Unauthorized (the account email has not been verified)',
				content: new OA\JsonContent(
					properties: [
						new OA\Property(
							property: 'message',
							type: 'string',
							example: 'Email address has not been verified'
						)
					]
				)
			),
			new OA\Response(
				response: HTTP_BAD_GATEWAY,
				description: 'Communication with the external email provider failed',
				content: new OA\JsonContent(
					properties: [
						new OA\Property(
							property: 'message',
							type: 'string'
						)
					],
					examples: [
						new OA\Examples(
							example: 'emailSendFailed',
							summary: 'Email delivery failed',
							value: ['message' => 'Message could not be sent.']
						),
						new OA\Examples(
							example: 'emailProviderError',
							summary: 'SMTP/Resend server failure',
							value: ['message' => 'Email server error']
						)
					]
				)
			)
		]
	)]

	public function requestPasswordReset()
	{
		$data = $this->receiveRequestData();

		$emailCriteria = ['email' => $data['email']];

		$userRecord = $this->Toostao_model->findUser($emailCriteria, 'users');
		if ($userRecord['success'] === false) {
			return $this->respond(HTTP_BAD_REQUEST, 'User not found');
		}
		$this->ensureAccountIsActive($userRecord['account_status']);
		$code = bin2hex(random_bytes(32));

		$tokenData = [
			'user_id' => $userRecord['id'],
			'token' => hash('sha256', $code),
			'expiration_date' => date('Y-m-d H:i:s', strtotime('+1 hour'))
		];

		$this->Toostao_model->saveToken($tokenData, 'password_reset_tokens');

		$link = LINK_RESET_PASSWORD . $code;

		$subject = 'Password reset instructions';
		$body = 'Click the link below to reset your password:<br>' . $link;
		$altbody = 'Click the link below to reset your password: ' . $link;
		$email = $this->sendEmail($data['email'], $subject, $body, $altbody);
		if ($email) {
			return $this->respond(HTTP_OK, 'Check your inbox or spam folder.');
		}
	}

	#[OA\POST(
		path: '/Controller/resetPassword',
		tags: ["Authentication"],
		summary: 'Resets the user password',
		description: 'Receives the authorization token, user ID, and new password from the web interface. Validates password requirements, token expiration, and that the new password differs from the previous password before updating the database.',
		requestBody: new OA\RequestBody(
			required: true,
			description: 'Information required to reset the password.',
			content: new OA\JsonContent(
				required: [
					'token',
					'password',
					'password_confirmation',
					'user_id'
				],
				properties: [
					new OA\Property(
						property: 'token',
						type: 'string',
						description: 'Security token received by email',
						example: 'ExampleToken'
					),
					new OA\Property(
						property: 'password',
						type: 'string',
						format: 'password',
						minLength: 12,
						maxLength: 100,
						description: 'New password that meets the security requirements',
						example: 'MyNewPassword@123'
					),
					new OA\Property(
						property: 'password_confirmation',
						type: 'string',
						format: 'password',
						minLength: 12,
						maxLength: 100,
						description: 'Confirmation of the new password',
						example: 'MyNewPassword@123'
					),
					new OA\Property(
						property: 'user_id',
						type: 'integer',
						description: 'Numeric user identifier',
						example: '21'
					)
				]
			)
		),
		responses: [
			new OA\Response(
				response: HTTP_OK,
				description: 'Password reset successfully',
				content: new OA\JsonContent(
					properties: [
						new OA\Property(
							property: 'message',
							type: 'string',
							example: 'Password changed successfully'
						)
					]
				)
			),
			new OA\Response(
				response: HTTP_BAD_REQUEST,
				description: 'Invalid request due to business rule or consistency validation failure',
				content: new OA\JsonContent(
					properties: [
						new OA\Property(
							property: 'message',
							type: 'string'
						)
					],
					examples: [
						new OA\Examples(
							example: 'passwordsDoNotMatch',
							summary: 'Password confirmation failed',
							value: ['message' => 'Passwords do not match']
						),
						new OA\Examples(
							example: 'passwordMatchesCurrent',
							summary: 'The current password cannot be reused',
							value: ['message' => 'The new password must differ from the current password']
						),
						new OA\Examples(
							example: 'missingFields',
							summary: 'Required fields were not provided',
							value: ['message' => 'Please fill in all fields']
						),
						new OA\Examples(
							example: 'userNotFound',
							summary: 'User was not found in the database',
							value: ['message' => 'User not found']
						)
					]
				)
			),
			new OA\Response(
				response: HTTP_UNAUTHORIZED,
				description: 'Unauthorized (password reset token is invalid, expired, or the account is unverified)',
				content: new OA\JsonContent(
					properties: [
						new OA\Property(
							property: 'message',
							type: 'string'
						)
					],
					examples: [
						new OA\Examples(
							example: 'tokenExpired',
							summary: 'Password reset token expired',
							value: ['message' => 'Token has expired']
						),
						new OA\Examples(
							example: 'accountNotVerified',
							summary: 'Account email has not been verified',
							value: ['message' => 'Email address has not been verified']
						)
					]
				)
			),
			new OA\Response(
				response: HTTP_UNPROCESSABLE_ENTITY,
				description: 'Password does not meet the minimum security requirements',
				content: new OA\JsonContent(
					properties: [
						new OA\Property(
							property: 'message',
							type: 'string',
							example: 'Password is weak or invalid'
						)
					]
				)
			),
			new OA\Response(
				response: HTTP_INTERNAL_SERVER_ERROR,
				description: 'Internal database error while saving the new password',
				content: new OA\JsonContent(
					properties: [
						new OA\Property(
							property: 'message',
							type: 'string',
							example: 'Error updating password'
						)
					]
				)
			)
		]
	)]

	public function resetPassword()
	{
		$json = file_get_contents('php://input');
		$data = json_decode($json, true);
		if (empty($data['password']) || empty($data['password_confirmation']) || empty($data['token']) || empty($data['user_id'])) {
			return $this->respond(HTTP_BAD_REQUEST, 'Please fill in all fields');
		}
		if (
			!preg_match(PASSWORD_REQUIRED, $data["password"]) ||
			strlen($data["password"]) < 12 ||
			strlen($data["password"]) > 100
		) {
			return $this->respond(HTTP_UNPROCESSABLE_ENTITY, 'Password is weak or invalid');
		}

		$passwordHash = password_hash($data["password"], PASSWORD_DEFAULT);
		$userCriteria = ['id' => $data['user_id']];
		$providedToken = $data["token"];

		$userRecord = $this->Toostao_model->findUser($userCriteria, 'users');
		if ($userRecord['success'] === false) {
			return $this->respond(HTTP_BAD_REQUEST, 'User not found');
		}

		$this->ensureAccountIsActive($userRecord["account_status"]);

		$storedToken = $this->Toostao_model->getPasswordResetToken($userRecord["id"]);
		$tokenHash = hash('sha256', $providedToken);

		if ($storedToken !== null && hash_equals($storedToken, $tokenHash)) {
			if ($data["password"] == $data["password_confirmation"]) {
				if (!password_verify($data["password"], $userRecord['password_hash'])) {
					$tokenValidity = $this->Toostao_model->isLatestTokenValid($userRecord['id'], 'password_reset_tokens');
					if (($tokenValidity['is_valid'] ?? null) == 1) {
						$updatePassword = $this->Toostao_model->updatePassword($passwordHash, $userRecord["email"]);
						if ($updatePassword) {
							$subject = 'Your password has been reset';
							$body = '<h1>Your password has been reset successfully</h1>';
							$altbody = 'Your password has been reset successfully.';
							$this->sendEmail($userRecord["email"], $subject, $body, $altbody);
							$this->Toostao_model->updateLatestStatusById(['user_id', $userRecord['id']], ['is_valid' => 0], 'password_reset_tokens');
							return $this->respond(HTTP_OK, 'Password changed successfully');
						} else {
							return $this->respond(HTTP_INTERNAL_SERVER_ERROR, 'Error updating password');
						}
					} else {
						return $this->respond(HTTP_UNAUTHORIZED, 'Token has expired');
					}
				} else {
					return $this->respond(HTTP_BAD_REQUEST, 'The new password must differ from the current password');
				}
			} else {
				return $this->respond(HTTP_BAD_REQUEST, 'Passwords do not match');
			}
		} else {
			return $this->respond(HTTP_UNAUTHORIZED, 'Token has expired');
		}
	}

	#[OA\POST(
		path: '/Controller/verifyEmail',
		tags: ["Authentication"],
		summary: "Activates the user account by verifying the email address",
		description: "Receives the activation token originally sent to the user's email address during registration. If the token is valid, activates the account in the database and sends a confirmation email.",
		requestBody: new OA\RequestBody(
			required: true,
			description: 'Secure account activation token.',
			content: new OA\JsonContent(
				required: [
					'token'
				],
				properties: [
					new OA\Property(
						property: 'token',
						type: 'string',
						description: 'SHA-256 hash generated during user registration.',
						example: 'b3faa340d2fa8fd8481e22d6f76bdd52430406d5a3f72f7897a105a5d38bd751'
					)
				]
			)
		),
		responses: [
			new OA\Response(
				response: HTTP_OK,
				description: 'User account activated and verified successfully',
				content: new OA\JsonContent(
					properties: [
						new OA\Property(
							property: 'message',
							type: 'string',
							example: 'Account verified'
						)
					]
				)
			),
			new OA\Response(
				response: HTTP_BAD_REQUEST,
				description: 'Invalid request (the account was already verified)',
				content: new OA\JsonContent(
					properties: [
						new OA\Property(
							property: 'message',
							type: 'string',
						)
					],
					examples: [
						new OA\Examples(
							example: 'missingFields',
							summary: 'Required fields were not provided',
							value: ['message' => 'Please fill in all fields']
						),
						new OA\Examples(
							example: 'userNotFound',
							summary: 'User was not found in the database',
							value: ['message' => 'User not found']
						)
					]
				)
			),
			new OA\Response(
				response: HTTP_UNAUTHORIZED,
				description: 'Authorization failed (the supplied token is invalid, malformed, or not present in the database)',
				content: new OA\JsonContent(
					properties: [
						new OA\Property(
							property: 'message',
							type: 'string',
							example: 'Invalid token'
						)
					]
				)
			)
		]
	)]

	public function verifyEmail()
	{
		$json = file_get_contents('php://input');
		$data = json_decode($json, true);

		if (empty($data["token"])) {
			return $this->respond(HTTP_BAD_REQUEST, 'Please fill in all fields');
		}

		$criteria = ['account_status_token' => $data['token']];

		$user = $this->Toostao_model->findUser($criteria, 'users');
		if ($user['success'] === false) {
			return $this->respond(HTTP_BAD_REQUEST, 'User not found');
		}
		if ($user['account_status'] == 0) {
			$this->Toostao_model->updateLatestStatus(['id', $user['id']], ['account_status' => 1], 'users');
			$subject = 'Your email address has been verified';
			$body = 'Your email address has been verified successfully.';
			$altbody = 'Your email address has been verified successfully.';
			$this->sendEmail($user['email'], $subject, $body, $altbody);
			return $this->respond(HTTP_OK, 'Account verified');
		}

		return $this->respond(HTTP_BAD_REQUEST, 'The account has already been verified');
	}

	public function cancelAccountDeletion()
	{
		$data = $this->receiveRequestData();
		$userRecord = $this->Toostao_model->findUser(['id' => $data['user_id']], 'users');
		if ($userRecord['success'] === false) {
			return $this->respond(HTTP_BAD_REQUEST, 'User not found');
		} else {
			if (password_verify($data['password'], $userRecord['password_hash'])) {
				$tokenValidity = $this->Toostao_model->isLatestTokenValid($data['user_id'], 'account_deletion_tokens');
				if (($tokenValidity['is_valid'] ?? null) == 1) {
					$this->Toostao_model->updateLatestStatusById(['user_id', $data['user_id']], ['is_valid' => 0], 'account_deletion_tokens');
					$this->Toostao_model->updateLatestStatus(['id', $data['user_id']], ['account_status' => 1], 'users');
					return $this->respond(HTTP_OK, "Account restored successfully");
				} else {
					return $this->respond(HTTP_CONFLICT, 'This account is not pending deletion.');
				}
			} else {
				return $this->respond(HTTP_UNAUTHORIZED, 'Invalid password');
			}
		}
	}

	#[OA\Get(
		path: '/Controller/viewVerifyEmail',
		tags: ["Interface (Views)"],
		summary: "Renders the email verification page",
		description: "Opened when the user clicks the activation link sent by email. Reads the token from the URL and displays the page used to verify the account.",
		parameters: [
			new OA\Parameter(
				name: 'token',
				in: 'query',
				required: true,
				description: 'Verification token originally sent by email.',
				schema: new OA\Schema(
					type: 'string',
					example: 'b3faa340d2fa8fd8481e22d6f...'
				),
			)
		],
		responses: [
			new OA\Response(
				response: HTTP_OK,
				description: 'HTML page loaded successfully.'
			)
		]
	)]

	public function viewVerifyEmail()
	{
		$token = $this->input->get('token');
		if (empty($token)) {
			exit;
		}
		http_response_code(HTTP_OK);
		return $this->load->view('VerifyEmail_view', ['token' => $token]);
	}

	public function viewCancelAccountDeletion()
	{
		$token = $this->input->get('token');
		$user_id = $this->Toostao_model->getUserIdByTokenHash($token, "account_deletion_tokens");
		if ($user_id) {
			http_response_code(HTTP_OK);
			return $this->load->view('CancelSoftDelete_view', ['token' => $token, 'user_id' => $user_id]);
		}
		return $this->load->view(
			'error_view',
			[
				'title' => 'Account deletion cancellation failed',
				'title2' => 'Could not cancel account deletion',
				'paragraph' => 'An unexpected error occurred while processing your request. Check the information provided and try again.',
				'errorCode' => 'ACCOUNT_DELETION_CANCELLATION_ERROR'
			]
		);
	}

	#[OA\Get(
		path: '/Controller/viewResetPassword',
		tags: ["Interface (Views)"],
		summary: 'Renders the password reset page',
		description: 'Opened from the password reset link sent by email. Finds the user ID associated with the token and renders the password reset form if the token is valid; otherwise, displays an error page.',
		parameters: [
			new OA\Parameter(
				name: 'token',
				in: 'query',
				required: true,
				description: 'Temporary password reset token.',
				schema: new OA\Schema(
					type: 'string',
					example: 'ExampleToken'
				),
			)
		],
		responses: [
			new OA\Response(
				response: HTTP_OK,
				description: 'HTML page for the password reset form or error page loaded successfully.'
			)
		]
	)]

	public function viewResetPassword()
	{
		$token = $this->input->get('token');
		$user_id = $this->Toostao_model->getUserIdByTokenHash(hash('sha256', $token), "password_reset_tokens");
		if ($user_id) {
			http_response_code(HTTP_OK);
			return $this->load->view('resetPassword_view', ['token' => $token, 'user_id' => $user_id]);
		}
		http_response_code(HTTP_BAD_REQUEST);
		return $this->load->view(
			'error_view',
			[
				'title' => 'Password reset failed',
				'title2' => 'Could not reset the account password',
				'paragraph' => 'An unexpected error occurred while processing your request. Check the information provided and try again.',
				'errorCode' => 'PASSWORD_RESET_ERROR'
			]
		);
	}

	public function deleteExpiredAccounts()
	{
		$data = $this->receiveRequestData();
		if ($data['DELETE_PASSWORD'] == DELETE_PASSWORD) {
			$deletedAccounts = $this->Toostao_model->deleteExpiredAccounts();
		} else {
			return $this->respond(HTTP_UNAUTHORIZED, 'Incorrect password');
		}
		return $this->respond(HTTP_OK, 'Accounts pending deletion for at least 15 days have been deleted.', ['deleted_account_count' => $deletedAccounts['count']]);
	}

	private function receiveRequestData()
	{
		$json = file_get_contents('php://input');
		$data = json_decode($json, true);
		if (empty($data)) {
			$this->respond(HTTP_BAD_REQUEST, 'Please fill in all fields');
			exit;
		}
		return $data;
	}

	private function respond(int $status, string $message, array $extra = [])
	{
		header('Content-Type: application/json');
		http_response_code($status);
		echo json_encode(array_merge(['message' => $message], $extra));
	}

	private function validateToken(string $token)
	{
		try {
			$decoded = (array) JWT::decode($token, new Key(JWT_SECRET, 'HS256'));
			return $decoded;
		} catch (ExpiredException $e) {
			$this->respond(HTTP_UNAUTHORIZED, 'Token has expired');
			exit;
		} catch (\Exception $e) {
			$this->respond(HTTP_UNAUTHORIZED, 'Invalid token');
			exit;
		}
	}

	private function generateToken(string $user_id)
	{
		$issuedAt = time();
		$expiresAt = $issuedAt + (60 * (60 * (2 * 24)));

		$payload = [
			'iss' => 'toostao.com.br',
			'iat' => $issuedAt,
			'exp' => $expiresAt,
			'sub' => $user_id,
		];

		$newToken = JWT::encode($payload, JWT_SECRET, 'HS256');

		return $newToken;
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
			$error = [htmlspecialchars($e->getMessage())];
			return $this->respond(HTTP_BAD_GATEWAY, 'Could not send the email', $error);
		}
	}

	private function ensureAccountIsActive(string $account_status)
	{
		if ($account_status == 0) {
			$this->respond(HTTP_UNAUTHORIZED, "Email address has not been verified");
			exit;
		} else if ($account_status == 2) {
			$this->respond(HTTP_UNAUTHORIZED, 'This account has been deleted and cannot continue.');
			exit;
		} else {
			return true;
		}
	}
}
