<?php
defined('BASEPATH') or exit('Acesso proibido!');

class Controller extends CI_Controller
{
	public function __construct()
	{
		parent::__construct();
		$this->load->helper('url');
	}

	public function cadastro()
	{
		$json = file_get_contents('php://input');
		$dados = json_decode($json, true);

		echo "CHEGUEI NO PHP";
	}
}
