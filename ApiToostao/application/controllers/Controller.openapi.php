<?php

// OpenAPI documentation extracted from Controller.php
// This file contains all attributes used to document the API.

if (!defined('HTTP_OK')) {
    define('HTTP_OK', 200);
    define('HTTP_BAD_REQUEST', 400);
    define('HTTP_UNAUTHORIZED', 401);
    define('HTTP_CONFLICT', 409);
    define('HTTP_UNPROCESSABLE_ENTITY', 422);
    define('HTTP_INTERNAL_SERVER_ERROR', 500);
    define('HTTP_BAD_GATEWAY', 502);
}

use OpenApi\Attributes as OA;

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

class ControllerOpenApiDocumentation
{
	//////////////////////////////
	//      Public functions    //
	//////////////////////////////
    //register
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
	
	//login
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
    		])]
    //requestPasswordReset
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

    //resetPassword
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
    

    //verifyEmail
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
	

	//////////////////////////////
	//      View Functions      //
	////////////////////////////// 
	//viewVerifyEmail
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

    //viewResetPassword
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
	function endpoint(){}
}
