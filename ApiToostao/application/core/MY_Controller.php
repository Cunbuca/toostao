<?php
defined('BASEPATH') OR exit('No direct script access allowed');

class MY_Controller extends CI_Controller
{
    public function __construct()
    {
        parent::__construct();

        header('Access-Control-Allow-Origin: *');
        header('Access-Control-Allow-Headers: Content-Type, Authorization');
        header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
        header('Access-Control-Max-Age: 86400');

        if (isset($_SERVER['REQUEST_METHOD']) && $_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
            http_response_code(204);
            exit;
        }
    }
    //////////////////////////////
	//     Private Functions    //
	//////////////////////////////

	protected function receiveRequestData()
	{
		$json = file_get_contents('php://input');
		$data = json_decode($json, true);
		if (empty($data)) {
			$this->respond(HTTP_BAD_REQUEST, 'Please fill in all fields');
			exit;
		}
		return $data;
	}

    protected function respond(int $status, string $message, array $extra = [])
	{
		http_response_code($status);
		header('Content-Type: application/json');
		echo json_encode(array_merge(['message' => $message], $extra));
	}

	protected function validateToken(string $token)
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

	protected function generateToken(string $user_id)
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

	protected function sendEmail(string $email, string $subject, string $body, string $altbody)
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

	protected function ensureAccountIsActive(string $account_status)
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
