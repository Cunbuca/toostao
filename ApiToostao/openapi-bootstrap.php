<?php

// openapi-bootstrap.php

define('BASEPATH', __DIR__ . '/system/');
define('APPPATH', __DIR__ . '/application/');
define('ENVIRONMENT', 'development');

// Placeholder values used only for static OpenAPI analysis.
$_ENV['JWT_SECRET'] = 'fake';
$_ENV['LINK_VERIFY_EMAIL'] = 'fake';
$_ENV['LINK_RESET_PASSWORD'] = 'fake';
$_ENV['RESEND_MAIL_API_KEY'] = 'fake';
$_ENV['PRODUCTION_EMAIL'] = 'fake@fake.com';
$_ENV['DEVELOPMENT_EMAIL'] = 'fake';
$_ENV['LINK_SOFTDELETE'] = 'fake';
$_ENV['DELETE_PASSWORD'] = 'fake';

if (!class_exists('CI_Controller')) {
    class CI_Controller {}
}
if (!class_exists('MY_Controller')) {
    class MY_Controller extends CI_Controller {}
}
if (!class_exists('CI_Model')) {
    class CI_Model {}
}

?>