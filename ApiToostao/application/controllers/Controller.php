<?php
defined('BASEPATH') or exit('Access denied!');

define('JWT_SECRET', $_ENV['JWT_SECRET']);
define('LINK_VERIFY_EMAIL', $_ENV['LINK_VERIFY_EMAIL']);
define('LINK_RESET_PASSWORD', $_ENV['LINK_RESET_PASSWORD']);
define('RESEND_MAIL_API_KEY', $_ENV['RESEND_MAIL_API_KEY']);
define('PRODUCTION_EMAIL', $_ENV['PRODUCTION_EMAIL']);
define('DEVELOPMENT_EMAIL', $_ENV['DEVELOPMENT_EMAIL']);
define('LINK_SOFTDELETE', $_ENV['LINK_SOFTDELETE']);
define('DELETE_PASSWORD', $_ENV['DELETE_PASSWORD']);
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

require 'vendor/autoload.php';

class Controller extends CI_Controller
{
	public function __construct()
	{
		parent::__construct();
		$this->load->helper('url');
		$this->load->model('Toostao_model');
		$this->load->library('PluggyService');
	}

	//////////////////////////////
	//      Public functions    //
	//////////////////////////////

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

	public function login()
	{
		$json = file_get_contents('php://input');
		$data = json_decode($json, true);

		$email = trim($data['email'] ?? '');
		$enteredPassword = $data['password'] ?? '';
		$invalidCredentialsMessage = 'Invalid email or password';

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
			return $this->respond(HTTP_OK, 'Login successful', ['new_token' => $this->generateToken($decodedToken['sub']), 'user_id' => $decodedToken['sub']]);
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
						return $this->respond(HTTP_OK, 'Login successful', ['new_token' => $this->generateToken($user['id']), 'user_id' => $user['id']]);
					} else {
						return $this->respond(HTTP_UNAUTHORIZED, $invalidCredentialsMessage);
					}
				} else {
					return $this->respond(HTTP_UNAUTHORIZED, $invalidCredentialsMessage);
				}
			}
		}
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

	//////////////////////////////
	//      View Functions      //
	//////////////////////////////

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

	//////////////////////////////
	//     Private Functions    //
	//////////////////////////////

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
		http_response_code($status);
		header('Access-Control-Allow-Origin: *');
		header('Access-Control-Allow-Methods: POST, GET, OPTIONS');
		header('Access-Control-Allow-Headers: Content-Type');
		header('Content-Type: application/json');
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
