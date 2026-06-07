<?php
defined('BASEPATH') or exit('Acesso proibido!');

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

		$dadosBanco = [
			'Nome'  => $dados['nome'],
			'NomeDeUsuario' => $dados['usuario'],
			'Email' => $dados['email'],
			'Senha' => password_hash($dados["senha"], PASSWORD_DEFAULT)
		];

		$usuario = $this->Toostao_model->cadastro_model($dadosBanco);

		if ($usuario) {
			echo "Cadastro Realizado";
		} else {
			echo "Cadastro não Efetuado";
		}
	}
}
